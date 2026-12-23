import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/geometry/facelet_position.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';

void main() {
  group('FaceletPosition', () {
    test('should store position and normal', () {
      const facelet = FaceletPosition(
        position: Vector3(0, 0, 1),
        normal: Vector3(0, 0, 1),
      );

      expect(facelet.position, equals(const Vector3(0, 0, 1)));
      expect(facelet.normal, equals(const Vector3(0, 0, 1)));
    });

    test('should compare facelet positions by value', () {
      const first = FaceletPosition(
        position: Vector3(1, 0, 0),
        normal: Vector3(1, 0, 0),
      );

      const second = FaceletPosition(
        position: Vector3(1, 0, 0),
        normal: Vector3(1, 0, 0),
      );

      expect(first, equals(second));
      expect(first.hashCode, equals(second.hashCode));
    });

    test('should distinguish different orientations', () {
      const first = FaceletPosition(
        position: Vector3(0, 0, 1),
        normal: Vector3(0, 0, 1),
      );

      const second = FaceletPosition(
        position: Vector3(0, 0, 1),
        normal: Vector3(0, 1, 0),
      );

      expect(first, isNot(equals(second)));
    });

    test('should provide a readable string representation', () {
      const facelet = FaceletPosition(
        position: Vector3(0, 0, 1),
        normal: Vector3(0, 0, 1),
      );

      expect(facelet.toString(), contains('FaceletPosition'));
    });
  });
}
