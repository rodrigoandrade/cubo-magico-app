import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';

void main() {
  group('CubeFace', () {
    test('should contain exactly six faces', () {
      expect(CubeFace.values.length, 6);
    });

    test('should have unique face notations', () {
      final notations = CubeFace.values.map((face) => face.notation).toSet();

      expect(notations.length, 6);
    });

    test('should have correct center colors', () {
      expect(CubeFace.up.centerColor, CubeColor.white);
      expect(CubeFace.down.centerColor, CubeColor.yellow);
      expect(CubeFace.left.centerColor, CubeColor.orange);
      expect(CubeFace.right.centerColor, CubeColor.red);
      expect(CubeFace.front.centerColor, CubeColor.green);
      expect(CubeFace.back.centerColor, CubeColor.blue);
    });

    test('should have valid unit normal vectors', () {
      for (final face in CubeFace.values) {
        final magnitudeSquared =
            face.normalX * face.normalX +
            face.normalY * face.normalY +
            face.normalZ * face.normalZ;

        expect(magnitudeSquared, 1);
      }
    });
  });
}
