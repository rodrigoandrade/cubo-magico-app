import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';

void main() {
  group('Vector3', () {
    test('should add two vectors', () {
      const a = Vector3(1, 2, 3);
      const b = Vector3(2, 3, 4);

      expect(a + b, equals(const Vector3(3, 5, 7)));
    });

    test('should subtract two vectors', () {
      const a = Vector3(5, 4, 3);
      const b = Vector3(2, 1, 1);

      expect(a - b, equals(const Vector3(3, 3, 2)));
    });

    test('should calculate dot product', () {
      const a = Vector3(1, 2, 3);
      const b = Vector3(4, 5, 6);

      expect(a.dot(b), equals(32));
    });

    test('should calculate cross product', () {
      const a = Vector3(1, 0, 0);
      const b = Vector3(0, 1, 0);

      expect(a.cross(b), equals(const Vector3(0, 0, 1)));
    });

    test('should negate vector', () {
      const vector = Vector3(1, -2, 3);

      expect(-vector, equals(const Vector3(-1, 2, -3)));
    });

    test('should compare vectors by coordinates', () {
      const a = Vector3(1, 2, 3);
      const b = Vector3(1, 2, 3);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });
}
