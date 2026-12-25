import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_edge_orientation_validator.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';

void main() {
  const validator = CubeEdgeOrientationValidator();
  const extractor = CubePieceExtractor();
  const engine = CubeMoveEngine();

  int index(CubeFace face, int row, int column) {
    return face.index * 9 + row * 3 + column;
  }

  CubeMove move(CubeFace face, MoveDirection direction) {
    return CubeMove(face: face, direction: direction);
  }

  Cube flipEdge(Cube cube, List<int> indexes) {
    final facelets = cube.facelets.toList();

    final firstColor = facelets[indexes.first];
    final secondColor = facelets[indexes.last];

    facelets[indexes.first] = secondColor;
    facelets[indexes.last] = firstColor;

    return Cube(facelets);
  }

  List<int> uf() => [index(CubeFace.up, 2, 1), index(CubeFace.front, 0, 1)];

  List<int> ur() => [index(CubeFace.up, 1, 2), index(CubeFace.right, 0, 1)];

  List<int> fr() => [index(CubeFace.front, 1, 2), index(CubeFace.right, 1, 0)];

  List<int> bl() => [index(CubeFace.back, 1, 2), index(CubeFace.left, 1, 0)];

  group('CubeEdgeOrientationValidator', () {
    test('should create a constant validator', () {
      expect(validator, isA<CubeEdgeOrientationValidator>());
    });

    test('should accept a solved cube', () {
      final result = validator.validate(Cube.solved());

      expect(result.isValid, isTrue);
    });

    test('should extract twelve edges from a solved cube', () {
      final edges = extractor.extractEdges(Cube.solved());

      expect(edges.length, 12);
    });

    test('should return zero orientation for every solved edge', () {
      final edges = extractor.extractEdges(Cube.solved());

      for (final edge in edges) {
        expect(validator.orientationOf(edge), 0);
      }
    });

    test('should return zero orientation sum for a solved cube', () {
      final edges = extractor.extractEdges(Cube.solved());

      expect(validator.orientationSum(edges), 0);
    });

    test('should reject a single flipped UF edge', () {
      final cube = flipEdge(Cube.solved(), uf());

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);
    });

    test('should reject a single flipped FR edge', () {
      final cube = flipEdge(Cube.solved(), fr());

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);
    });

    test('should accept two flipped edges', () {
      var cube = Cube.solved();

      cube = flipEdge(cube, uf());
      cube = flipEdge(cube, ur());

      final result = validator.validate(cube);

      expect(result.isValid, isTrue);
    });

    test('should reject three flipped edges', () {
      var cube = Cube.solved();

      cube = flipEdge(cube, uf());
      cube = flipEdge(cube, ur());
      cube = flipEdge(cube, fr());

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);
    });

    test('should accept four flipped edges', () {
      var cube = Cube.solved();

      cube = flipEdge(cube, uf());
      cube = flipEdge(cube, ur());
      cube = flipEdge(cube, fr());
      cube = flipEdge(cube, bl());

      final result = validator.validate(cube);

      expect(result.isValid, isTrue);
    });

    test('should reject an empty edge collection', () {
      final result = validator.validateEdges([]);

      expect(result.isValid, isFalse);
    });

    test('should reject eleven edges', () {
      final edges = extractor.extractEdges(Cube.solved()).take(11).toList();

      final result = validator.validateEdges(edges);

      expect(result.isValid, isFalse);
    });

    test('should reject thirteen edges', () {
      final edges = extractor.extractEdges(Cube.solved()).toList();

      edges.add(edges.first);

      final result = validator.validateEdges(edges);

      expect(result.isValid, isFalse);
    });

    test('should reject corner pieces as edge orientations', () {
      final corner = extractor.extractCorners(Cube.solved()).first;

      expect(validator.orientationOf(corner), isNull);
    });

    test('should return null for an undefined orientation sum', () {
      final corner = extractor.extractCorners(Cube.solved()).first;

      expect(validator.orientationSum([corner]), isNull);
    });

    test('should return zero for an empty orientation sum', () {
      expect(validator.orientationSum([]), 0);
    });

    test('should reject an invalid edge position', () {
      final edge = CubePiece(
        type: CubePieceType.edge,
        position: const Vector3(0, 0, 0),
        stickers: {
          CubeFace.up: CubeColor.white,
          CubeFace.front: CubeColor.green,
        },
      );

      expect(validator.orientationOf(edge), isNull);
    });

    test('should reject an edge without a reference color', () {
      final edge = CubePiece(
        type: CubePieceType.edge,
        position: const Vector3(0, 1, 1),
        stickers: {
          CubeFace.up: CubeColor.red,
          CubeFace.front: CubeColor.orange,
        },
      );

      expect(validator.orientationOf(edge), isNull);
    });

    test('should return the expected validation error', () {
      final cube = flipEdge(Cube.solved(), uf());

      final result = validator.validate(cube);

      expect(
        result.hasError(CubeValidationError.invalidEdgeOrientation),
        isTrue,
      );
    });

    test('should preserve the invariant after every basic move', () {
      for (final face in CubeFace.values) {
        for (final direction in MoveDirection.values) {
          final cube = engine.applyMove(Cube.solved(), move(face, direction));

          final result = validator.validate(cube);

          expect(
            result.isValid,
            isTrue,
            reason: 'Failed for $face and $direction',
          );
        }
      }
    });

    test('should preserve expected basic move orientation sums', () {
      for (final face in CubeFace.values) {
        final cube = engine.applyMove(
          Cube.solved(),
          move(face, MoveDirection.clockwise),
        );

        final edges = extractor.extractEdges(cube);

        final sum = validator.orientationSum(edges);

        final expectedSum = switch (face) {
          CubeFace.front => 4,
          CubeFace.back => 4,
          CubeFace.up => 0,
          CubeFace.down => 0,
          CubeFace.left => 0,
          CubeFace.right => 0,
        };

        expect(sum, expectedSum, reason: 'Unexpected sum for $face');
      }
    });

    test('should preserve the invariant after a legal sequence', () {
      final cube = engine.applyMoves(Cube.solved(), [
        move(CubeFace.right, MoveDirection.clockwise),
        move(CubeFace.up, MoveDirection.clockwise),
        move(CubeFace.front, MoveDirection.counterClockwise),
        move(CubeFace.left, MoveDirection.doubleTurn),
        move(CubeFace.down, MoveDirection.clockwise),
        move(CubeFace.back, MoveDirection.counterClockwise),
      ]);

      final result = validator.validate(cube);

      expect(result.isValid, isTrue);
    });

    test('should preserve the invariant after random legal sequences', () {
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
            reason: 'Failed at sequence $sequence, step $step',
          );
        }
      }
    });

    test('should preserve orientation after move and inverse', () {
      final original = Cube.solved();

      final cubeMove = move(CubeFace.right, MoveDirection.clockwise);

      final moved = engine.applyMove(original, cubeMove);

      final restored = engine.applyMove(moved, cubeMove.inverse);

      final result = validator.validate(restored);

      expect(restored, original);
      expect(result.isValid, isTrue);
    });
  });
}
