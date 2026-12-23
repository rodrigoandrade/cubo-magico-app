import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';

void main() {
  group('Cube', () {
    test('should create a cube with 54 facelets', () {
      final cube = Cube.solved();

      expect(cube.facelets.length, 54);
    });

    test('should initialize each face with its center color', () {
      final cube = Cube.solved();

      for (final face in CubeFace.values) {
        for (var row = 0; row < 3; row++) {
          for (var column = 0; column < 3; column++) {
            expect(cube.colorAt(face, row, column), face.centerColor);
          }
        }
      }
    });

    test('should identify a solved cube', () {
      final cube = Cube.solved();

      expect(cube.isSolved, isTrue);
    });

    test('should return the correct center color', () {
      final cube = Cube.solved();

      for (final face in CubeFace.values) {
        expect(cube.colorAt(face, 1, 1), face.centerColor);
      }
    });

    test('should create an equal independent copy', () {
      final cube = Cube.solved();
      final copy = cube.copy();

      expect(copy, equals(cube));
      expect(identical(copy, cube), isFalse);
      expect(copy.hashCode, cube.hashCode);
    });

    test('should reject invalid row and column', () {
      final cube = Cube.solved();

      expect(() => cube.colorAt(CubeFace.front, -1, 0), throwsRangeError);

      expect(() => cube.colorAt(CubeFace.front, 0, 3), throwsRangeError);
    });
  });
}
