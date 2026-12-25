import 'package:flutter_test/flutter_test.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_corner_orientation_validator.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';

void main() {
  group('CubeCornerOrientationValidator', () {
    const validator = CubeCornerOrientationValidator();
    const extractor = CubePieceExtractor();
    const engine = CubeMoveEngine();

    CubeMove move(CubeFace face, MoveDirection direction) {
      return CubeMove(face: face, direction: direction);
    }

    int index(CubeFace face, int row, int column) {
      return face.index * 9 + row * 3 + column;
    }

    Cube twist(Cube cube, List<int> indexes, {bool inverse = false}) {
      final facelets = cube.facelets.toList();
      final colors = indexes.map((index) => facelets[index]).toList();

      for (var i = 0; i < indexes.length; i++) {
        final sourceIndex = inverse
            ? (i + 1) % indexes.length
            : (i + indexes.length - 1) % indexes.length;

        facelets[indexes[i]] = colors[sourceIndex];
      }

      return Cube(facelets);
    }

    final urf = [
      index(CubeFace.up, 2, 2),
      index(CubeFace.right, 0, 0),
      index(CubeFace.front, 0, 2),
    ];

    final ufl = [
      index(CubeFace.up, 2, 0),
      index(CubeFace.front, 0, 0),
      index(CubeFace.left, 0, 2),
    ];

    final ulb = [
      index(CubeFace.up, 0, 0),
      index(CubeFace.left, 0, 0),
      index(CubeFace.back, 0, 2),
    ];

    test('should create a constant validator', () {
      const instance = CubeCornerOrientationValidator();

      expect(instance, isA<CubeCornerOrientationValidator>());
    });

    test('should accept a solved cube', () {
      final result = validator.validate(Cube.solved());

      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('should extract eight corners from a solved cube', () {
      final corners = extractor.extractCorners(Cube.solved());

      expect(corners, hasLength(8));
    });

    test('should return zero orientation for every solved corner', () {
      final corners = extractor.extractCorners(Cube.solved());

      for (final corner in corners) {
        expect(validator.orientationOf(corner), 0);
      }
    });

    test('should return zero orientation sum for a solved cube', () {
      final corners = extractor.extractCorners(Cube.solved());

      expect(validator.orientationSum(corners), 0);
    });

    test('should reject a single twisted corner', () {
      final cube = twist(Cube.solved(), urf);

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);
      expect(
        result.errors,
        contains(CubeValidationError.invalidCornerOrientation),
      );
    });

    test('should reject a single corner twisted in the inverse direction', () {
      final cube = twist(Cube.solved(), urf, inverse: true);

      final result = validator.validate(cube);

      expect(result.isValid, isFalse);
      expect(
        result.errors,
        contains(CubeValidationError.invalidCornerOrientation),
      );
    });

    test('should distinguish the two possible corner twists', () {
      final firstCube = twist(Cube.solved(), urf);

      final secondCube = twist(Cube.solved(), urf, inverse: true);

      final firstCorners = extractor.extractCorners(firstCube);
      final secondCorners = extractor.extractCorners(secondCube);

      final firstSum = validator.orientationSum(firstCorners);
      final secondSum = validator.orientationSum(secondCorners);

      expect(firstSum, isNotNull);
      expect(secondSum, isNotNull);
      expect(firstSum! % 3, isNot(secondSum! % 3));
      expect((firstSum + secondSum) % 3, 0);
    });

    test('should accept two complementary corner twists', () {
      var cube = twist(Cube.solved(), urf);

      cube = twist(cube, ufl, inverse: true);

      final result = validator.validate(cube);

      expect(result.isValid, isTrue);
    });

    test('should accept three consistently twisted corners', () {
      var cube = twist(Cube.solved(), urf);

      cube = twist(cube, ufl);
      cube = twist(cube, ulb);

      final corners = extractor.extractCorners(cube);
      final sum = validator.orientationSum(corners);

      expect(sum, isNotNull);
      expect(sum! % 3, 0);
      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should preserve the invariant after every basic move', () {
      for (final face in CubeFace.values) {
        for (final direction in MoveDirection.values) {
          final cube = engine.applyMove(Cube.solved(), move(face, direction));

          final result = validator.validate(cube);

          expect(
            result.isValid,
            isTrue,
            reason: 'Failed for $face / $direction',
          );
        }
      }
    });

    test('should preserve the invariant after a legal move sequence', () {
      final moves = [
        move(CubeFace.right, MoveDirection.clockwise),
        move(CubeFace.up, MoveDirection.clockwise),
        move(CubeFace.front, MoveDirection.counterClockwise),
        move(CubeFace.left, MoveDirection.doubleTurn),
        move(CubeFace.down, MoveDirection.clockwise),
        move(CubeFace.back, MoveDirection.counterClockwise),
        move(CubeFace.right, MoveDirection.doubleTurn),
      ];

      final cube = engine.applyMoves(Cube.solved(), moves);

      expect(validator.validate(cube).isValid, isTrue);
    });

    test('should reject an empty collection of corners', () {
      final result = validator.validateCorners([]);

      expect(result.isValid, isFalse);
    });

    test('should reject a collection with only seven corners', () {
      final corners = extractor.extractCorners(Cube.solved()).take(7);

      final result = validator.validateCorners(corners);

      expect(result.isValid, isFalse);
    });

    test('should reject edge pieces as corner orientations', () {
      final edges = extractor.extractEdges(Cube.solved());

      for (final edge in edges) {
        expect(validator.orientationOf(edge), isNull);
      }
    });

    test('should reject an undefined orientation sum', () {
      final edges = extractor.extractEdges(Cube.solved());

      expect(validator.orientationSum(edges), isNull);
    });

    test('should return the expected orientation error', () {
      final cube = twist(Cube.solved(), urf);

      final result = validator.validate(cube);

      expect(
        result.errors,
        contains(CubeValidationError.invalidCornerOrientation),
      );
    });

    test('should preserve orientation after a move and its inverse', () {
      final moves = [
        move(CubeFace.right, MoveDirection.clockwise),
        move(CubeFace.right, MoveDirection.counterClockwise),
      ];

      final cube = engine.applyMoves(Cube.solved(), moves);

      expect(validator.validate(cube).isValid, isTrue);
    });
  });
}
