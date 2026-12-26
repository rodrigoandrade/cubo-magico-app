import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_physical_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';

void main() {
  const validator = CubePhysicalValidator();
  const engine = CubeMoveEngine();

  int index(CubeFace face, int row, int column) {
    return face.index * 9 + row * 3 + column;
  }

  CubeMove move(CubeFace face, MoveDirection direction) {
    return CubeMove(face: face, direction: direction);
  }

  Cube swapFacelets(Cube cube, int firstIndex, int secondIndex) {
    final facelets = cube.facelets.toList();

    final temporary = facelets[firstIndex];

    facelets[firstIndex] = facelets[secondIndex];
    facelets[secondIndex] = temporary;

    return Cube(facelets);
  }

  Cube rotateCorner(Cube cube, List<int> indexes, {bool inverse = false}) {
    final facelets = cube.facelets.toList();

    final first = facelets[indexes[0]];
    final second = facelets[indexes[1]];
    final third = facelets[indexes[2]];

    if (inverse) {
      facelets[indexes[0]] = third;
      facelets[indexes[1]] = first;
      facelets[indexes[2]] = second;
    } else {
      facelets[indexes[0]] = second;
      facelets[indexes[1]] = third;
      facelets[indexes[2]] = first;
    }

    return Cube(facelets);
  }

  Cube replaceColor(Cube cube, int faceletIndex, CubeColor color) {
    final facelets = cube.facelets.toList();

    facelets[faceletIndex] = color;

    return Cube(facelets);
  }

  List<int> upRightFrontCorner() {
    return [
      index(CubeFace.up, 2, 2),
      index(CubeFace.right, 0, 0),
      index(CubeFace.front, 0, 2),
    ];
  }

  List<int> upFrontLeftCorner() {
    return [
      index(CubeFace.up, 2, 0),
      index(CubeFace.front, 0, 0),
      index(CubeFace.left, 0, 2),
    ];
  }

  List<int> upFrontEdge() {
    return [index(CubeFace.up, 2, 1), index(CubeFace.front, 0, 1)];
  }

  List<int> upRightEdge() {
    return [index(CubeFace.up, 1, 2), index(CubeFace.right, 0, 1)];
  }

  group('CubePhysicalValidator', () {
    test('should create a constant validator', () {
      expect(validator, isA<CubePhysicalValidator>());
    });

    test('should accept a solved cube', () {
      final cube = Cube.solved();

      final result = validator.validate(cube);

      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('should not modify the original cube', () {
      final cube = Cube.solved();

      final originalFacelets = cube.facelets.toList();

      validator.validate(cube);

      expect(cube.facelets, equals(originalFacelets));
    });

    test('should accept solved cube facelets', () {
      final cube = Cube.solved();

      final result = validator.validateFacelets(cube.facelets);

      expect(result.isValid, isTrue);
    });

    test('should reject an empty facelet collection', () {
      final result = validator.validateFacelets([]);

      expect(result.isValid, isFalse);

      expect(result.hasError(CubeValidationError.invalidFaceletCount), isTrue);
    });

    test('should reject fewer than 54 facelets', () {
      final facelets = Cube.solved().facelets.take(53).toList();

      final result = validator.validateFacelets(facelets);

      expect(result.isValid, isFalse);

      expect(result.hasError(CubeValidationError.invalidFaceletCount), isTrue);
    });

    test('should reject more than 54 facelets', () {
      final facelets = [...Cube.solved().facelets, CubeColor.white];

      final result = validator.validateFacelets(facelets);

      expect(result.isValid, isFalse);

      expect(result.hasError(CubeValidationError.invalidFaceletCount), isTrue);
    });

    test('should reject an incorrect color count', () {
      final cube = replaceColor(
        Cube.solved(),
        index(CubeFace.front, 0, 0),
        CubeColor.red,
      );

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);

      expect(result.hasError(CubeValidationError.invalidColorCount), isTrue);
    });

    test('should reject an invalid center', () {
      final cube = replaceColor(
        Cube.solved(),
        index(CubeFace.up, 1, 1),
        CubeColor.red,
      );

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);

      expect(result.hasError(CubeValidationError.invalidCenter), isTrue);
    });

    test('should accept every basic legal move', () {
      for (final face in CubeFace.values) {
        for (final direction in MoveDirection.values) {
          final cube = engine.applyMove(Cube.solved(), move(face, direction));

          final result = validator.validate(cube);

          expect(
            result.isValid,
            isTrue,
            reason: 'Failed for ${face.name} ${direction.name}',
          );
        }
      }
    });

    test('should reject a single twisted corner', () {
      final cube = rotateCorner(Cube.solved(), upRightFrontCorner());

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);

      expect(
        result.hasError(CubeValidationError.invalidCornerOrientation),
        isTrue,
      );
    });

    test('should reject an inverse twisted corner', () {
      final cube = rotateCorner(
        Cube.solved(),
        upRightFrontCorner(),
        inverse: true,
      );

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);

      expect(
        result.hasError(CubeValidationError.invalidCornerOrientation),
        isTrue,
      );
    });

    test('should accept complementary corner twists', () {
      var cube = Cube.solved();

      cube = rotateCorner(cube, upRightFrontCorner());

      cube = rotateCorner(cube, upFrontLeftCorner(), inverse: true);

      final result = validator.validate(cube);

      expect(result.isValid, isTrue);
    });

    test('should reject a single flipped edge', () {
      final indexes = upFrontEdge();

      final cube = swapFacelets(Cube.solved(), indexes[0], indexes[1]);

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);

      expect(
        result.hasError(CubeValidationError.invalidEdgeOrientation),
        isTrue,
      );
    });

    test('should accept two flipped edges', () {
      var cube = Cube.solved();

      final firstEdge = upFrontEdge();
      final secondEdge = upRightEdge();

      cube = swapFacelets(cube, firstEdge[0], firstEdge[1]);

      cube = swapFacelets(cube, secondEdge[0], secondEdge[1]);

      final result = validator.validate(cube);

      expect(result.isValid, isTrue);
    });

    test('should reject a single permutation of two edges', () {
      final cube = swapFacelets(
        Cube.solved(),
        index(CubeFace.right, 0, 1),
        index(CubeFace.front, 0, 1),
      );

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);

      expect(
        result.hasError(CubeValidationError.invalidPermutationParity),
        isTrue,
      );
    });

    test('should reject a single permutation of two corners', () {
      final cube = swapFacelets(
        Cube.solved(),
        index(CubeFace.right, 0, 0),
        index(CubeFace.left, 0, 2),
      );

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);

      expect(
        result.hasError(CubeValidationError.invalidPermutationParity),
        isTrue,
      );
    });

    test('should accept compatible corner and edge swaps', () {
      var cube = Cube.solved();

      // Swap two edges while preserving their orientation.
      cube = swapFacelets(
        cube,
        index(CubeFace.right, 0, 1),
        index(CubeFace.front, 0, 1),
      );

      // Swap the URF and UFL corner pieces while preserving
      // their chirality.
      //
      // URF ordering: [Up, Right, Front]
      // UFL ordering: [Up, Front, Left]
      //
      // Up <-> Up does not require a swap because both
      // facelets have the same color.

      // URF Right <-> UFL Front
      cube = swapFacelets(
        cube,
        index(CubeFace.right, 0, 0),
        index(CubeFace.front, 0, 0),
      );

      // URF Front <-> UFL Left
      cube = swapFacelets(
        cube,
        index(CubeFace.front, 0, 2),
        index(CubeFace.left, 0, 2),
      );

      final result = validator.validate(cube);

      expect(
        result.isValid,
        isTrue,
        reason:
            'A compatible corner and edge permutation '
            'must preserve physical cube validity. '
            'Validation errors: ${result.errors}',
      );
    });

    test('should collect multiple physical errors', () {
      var cube = Cube.solved();

      cube = rotateCorner(cube, upRightFrontCorner());

      final edge = upFrontEdge();

      cube = swapFacelets(cube, edge[0], edge[1]);

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);

      expect(
        result.hasError(CubeValidationError.invalidCornerOrientation),
        isTrue,
      );

      expect(
        result.hasError(CubeValidationError.invalidEdgeOrientation),
        isTrue,
      );
    });

    test('should accept a legal sequence of moves', () {
      final moves = [
        move(CubeFace.right, MoveDirection.clockwise),
        move(CubeFace.up, MoveDirection.clockwise),
        move(CubeFace.front, MoveDirection.counterClockwise),
        move(CubeFace.left, MoveDirection.doubleTurn),
        move(CubeFace.down, MoveDirection.clockwise),
        move(CubeFace.back, MoveDirection.counterClockwise),
      ];

      final cube = engine.applyMoves(Cube.solved(), moves);

      final result = validator.validate(cube);

      expect(result.isValid, isTrue, reason: result.errors.toString());
    });
  });

  group('CubePhysicalValidator - Random integration', () {
    test('should preserve physical validity after 3000 random moves', () {
      final random = Random(42);

      for (var sequence = 0; sequence < 100; sequence++) {
        var cube = Cube.solved();

        for (var step = 0; step < 30; step++) {
          final face = CubeFace.values[random.nextInt(CubeFace.values.length)];

          final direction =
              MoveDirection.values[random.nextInt(MoveDirection.values.length)];

          cube = engine.applyMove(cube, move(face, direction));

          final result = validator.validate(cube);

          expect(
            result.isValid,
            isTrue,
            reason:
                'Sequence: $sequence, '
                'Step: $step, '
                'Face: ${face.name}, '
                'Direction: ${direction.name}, '
                'Errors: ${result.errors}',
          );
        }
      }
    });

    test('should accept 100 random final configurations', () {
      final random = Random(123);

      for (var sequence = 0; sequence < 100; sequence++) {
        var cube = Cube.solved();

        for (var step = 0; step < 50; step++) {
          final face = CubeFace.values[random.nextInt(CubeFace.values.length)];

          final direction =
              MoveDirection.values[random.nextInt(MoveDirection.values.length)];

          cube = engine.applyMove(cube, move(face, direction));
        }

        final result = validator.validate(cube);

        expect(
          result.isValid,
          isTrue,
          reason:
              'Sequence: $sequence, '
              'Errors: ${result.errors}',
        );
      }
    });
  });
}
