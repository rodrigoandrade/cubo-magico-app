import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/geometry/cube_rotation.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';

void main() {
  group('CubeRotation', () {
    const vector = Vector3(1, 2, 3);

    test('should rotate around X axis by 90 degrees', () {
      expect(CubeRotation.rotateX(vector, 1), equals(const Vector3(1, -3, 2)));
    });

    test('should rotate around Y axis by 90 degrees', () {
      expect(CubeRotation.rotateY(vector, 1), equals(const Vector3(3, 2, -1)));
    });

    test('should rotate around Z axis by 90 degrees', () {
      expect(CubeRotation.rotateZ(vector, 1), equals(const Vector3(-2, 1, 3)));
    });

    test('four quarter turns should restore original vector', () {
      expect(CubeRotation.rotateX(vector, 4), equals(vector));
      expect(CubeRotation.rotateY(vector, 4), equals(vector));
      expect(CubeRotation.rotateZ(vector, 4), equals(vector));
    });

    test('two half turns should restore original vector', () {
      expect(
        CubeRotation.rotateX(CubeRotation.rotateX(vector, 2), 2),
        equals(vector),
      );

      expect(
        CubeRotation.rotateY(CubeRotation.rotateY(vector, 2), 2),
        equals(vector),
      );

      expect(
        CubeRotation.rotateZ(CubeRotation.rotateZ(vector, 2), 2),
        equals(vector),
      );
    });

    test('rotation by 90 and 270 degrees should restore original vector', () {
      expect(
        CubeRotation.rotateX(CubeRotation.rotateX(vector, 1), 3),
        equals(vector),
      );

      expect(
        CubeRotation.rotateY(CubeRotation.rotateY(vector, 1), 3),
        equals(vector),
      );

      expect(
        CubeRotation.rotateZ(CubeRotation.rotateZ(vector, 1), 3),
        equals(vector),
      );
    });

    test('should preserve vector length squared', () {
      final originalLength = vector.dot(vector);

      expect(
        CubeRotation.rotateX(vector, 1).dot(CubeRotation.rotateX(vector, 1)),
        originalLength,
      );

      expect(
        CubeRotation.rotateY(vector, 1).dot(CubeRotation.rotateY(vector, 1)),
        originalLength,
      );

      expect(
        CubeRotation.rotateZ(vector, 1).dot(CubeRotation.rotateZ(vector, 1)),
        originalLength,
      );
    });

    test('should support negative quarter turns', () {
      expect(
        CubeRotation.rotateX(vector, -1),
        equals(CubeRotation.rotateX(vector, 3)),
      );

      expect(
        CubeRotation.rotateY(vector, -1),
        equals(CubeRotation.rotateY(vector, 3)),
      );

      expect(
        CubeRotation.rotateZ(vector, -1),
        equals(CubeRotation.rotateZ(vector, 3)),
      );
    });
  });
}
