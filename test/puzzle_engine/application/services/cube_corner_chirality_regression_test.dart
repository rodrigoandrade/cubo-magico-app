import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_physical_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_corner_chirality_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';

void main() {
  const validator = CubePhysicalValidator();

  const chiralityValidator = CubeCornerChiralityValidator();

  const engine = CubeMoveEngine();

  int index(CubeFace face, int row, int column) {
    return face.index * 9 + row * 3 + column;
  }

  final corners = <List<int>>[
    // URF
    [
      index(CubeFace.up, 2, 2),
      index(CubeFace.right, 0, 0),
      index(CubeFace.front, 0, 2),
    ],

    // UFL
    [
      index(CubeFace.up, 2, 0),
      index(CubeFace.front, 0, 0),
      index(CubeFace.left, 0, 2),
    ],

    // ULB
    [
      index(CubeFace.up, 0, 0),
      index(CubeFace.left, 0, 0),
      index(CubeFace.back, 0, 2),
    ],

    // UBR
    [
      index(CubeFace.up, 0, 2),
      index(CubeFace.back, 0, 0),
      index(CubeFace.right, 0, 2),
    ],

    // DFR
    [
      index(CubeFace.down, 0, 2),
      index(CubeFace.front, 2, 2),
      index(CubeFace.right, 2, 0),
    ],

    // DLF
    [
      index(CubeFace.down, 0, 0),
      index(CubeFace.left, 2, 2),
      index(CubeFace.front, 2, 0),
    ],

    // DBL
    [
      index(CubeFace.down, 2, 0),
      index(CubeFace.back, 2, 2),
      index(CubeFace.left, 2, 0),
    ],

    // DRB
    [
      index(CubeFace.down, 2, 2),
      index(CubeFace.right, 2, 2),
      index(CubeFace.back, 2, 0),
    ],
  ];

  Cube mirrorCorner(Cube cube, List<int> indexes) {
    final facelets = cube.facelets.toList();

    final temporary = facelets[indexes[1]];

    facelets[indexes[1]] = facelets[indexes[2]];

    facelets[indexes[2]] = temporary;

    return Cube(facelets);
  }

  Cube rotateCorner(Cube cube, List<int> indexes) {
    final facelets = cube.facelets.toList();

    final first = facelets[indexes[0]];
    final second = facelets[indexes[1]];
    final third = facelets[indexes[2]];

    facelets[indexes[0]] = second;
    facelets[indexes[1]] = third;
    facelets[indexes[2]] = first;

    return Cube(facelets);
  }

  group('CubePhysicalValidator - Corner Chirality', () {
    test('should accept a solved cube', () {
      final result = validator.validate(Cube.solved());

      expect(result.isValid, isTrue);
    });

    test('should reject a mirrored URF corner', () {
      final cube = mirrorCorner(Cube.solved(), corners.first);

      final result = validator.validate(cube);

      expect(
        result.isValid,
        isFalse,
        reason:
            'A mirrored corner cannot be produced '
            'by legal cube rotations.',
      );

      expect(
        result.hasError(CubeValidationError.invalidCornerChirality),
        isTrue,
      );
    });

    test('should reject every mirrored corner position', () {
      for (final corner in corners) {
        final cube = mirrorCorner(Cube.solved(), corner);

        final result = validator.validate(cube);

        expect(result.isValid, isFalse, reason: 'Mirrored corner: $corner');

        expect(
          result.hasError(CubeValidationError.invalidCornerChirality),
          isTrue,
        );
      }
    });

    test('should accept cyclic corner rotations '
        'in the chirality validator', () {
      for (final corner in corners) {
        final cube = rotateCorner(Cube.solved(), corner);

        final result = chiralityValidator.validate(cube);

        expect(
          result.isValid,
          isTrue,
          reason:
              'Cyclic rotation must preserve '
              'corner handedness.',
        );
      }
    });

    test('should preserve chirality after every '
        'basic legal move', () {
      for (final face in CubeFace.values) {
        for (final direction in MoveDirection.values) {
          final cube = engine.applyMove(
            Cube.solved(),
            CubeMove(face: face, direction: direction),
          );

          final result = validator.validate(cube);

          expect(
            result.isValid,
            isTrue,
            reason:
                'Legal move ${face.name} '
                '${direction.name} must '
                'preserve physical validity.',
          );
        }
      }
    });
  });
}
