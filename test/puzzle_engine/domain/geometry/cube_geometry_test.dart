import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/geometry/cube_geometry.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/facelet_position.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';

void main() {
  group('CubeGeometry', () {
    test('should generate exactly 54 facelets', () {
      expect(CubeGeometry.allFacelets.length, 54);
    });

    test('should map front face coordinates correctly', () {
      expect(
        CubeGeometry.faceletAt(CubeFace.front, 0, 0),
        equals(
          const FaceletPosition(
            position: Vector3(-1, 1, 1),
            normal: Vector3(0, 0, 1),
          ),
        ),
      );

      expect(
        CubeGeometry.faceletAt(CubeFace.front, 1, 1),
        equals(
          const FaceletPosition(
            position: Vector3(0, 0, 1),
            normal: Vector3(0, 0, 1),
          ),
        ),
      );

      expect(
        CubeGeometry.faceletAt(CubeFace.front, 2, 2),
        equals(
          const FaceletPosition(
            position: Vector3(1, -1, 1),
            normal: Vector3(0, 0, 1),
          ),
        ),
      );
    });

    test('should generate nine facelets per face', () {
      for (final face in CubeFace.values) {
        final facelets = [
          for (var row = 0; row < 3; row++)
            for (var column = 0; column < 3; column++)
              CubeGeometry.faceletAt(face, row, column),
        ];

        expect(facelets.length, 9);
        expect(
          facelets.every(
            (facelet) =>
                facelet.normal.x == face.normalX &&
                facelet.normal.y == face.normalY &&
                facelet.normal.z == face.normalZ,
          ),
          isTrue,
        );
      }
    });

    test('should generate unique position and normal pairs', () {
      final facelets = CubeGeometry.allFacelets;

      expect(facelets.toSet().length, 54);
    });

    test('should reject invalid row and column', () {
      expect(
        () => CubeGeometry.faceletAt(CubeFace.front, -1, 0),
        throwsRangeError,
      );

      expect(
        () => CubeGeometry.faceletAt(CubeFace.front, 0, 3),
        throwsRangeError,
      );
    });
  });
}
