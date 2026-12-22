import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';

void main() {
  group('CubeMove', () {
    test('should generate clockwise notation', () {
      const move = CubeMove(
        face: CubeFace.right,
        direction: MoveDirection.clockwise,
      );

      expect(move.notation, 'R');
    });

    test('should generate counter-clockwise notation', () {
      const move = CubeMove(
        face: CubeFace.up,
        direction: MoveDirection.counterClockwise,
      );

      expect(move.notation, "U'");
    });

    test('should generate double turn notation', () {
      const move = CubeMove(
        face: CubeFace.front,
        direction: MoveDirection.doubleTurn,
      );

      expect(move.notation, 'F2');
    });

    test('should return the inverse move', () {
      const move = CubeMove(
        face: CubeFace.right,
        direction: MoveDirection.clockwise,
      );

      expect(
        move.inverse,
        const CubeMove(
          face: CubeFace.right,
          direction: MoveDirection.counterClockwise,
        ),
      );
    });

    test('double turn should be its own inverse', () {
      const move = CubeMove(
        face: CubeFace.left,
        direction: MoveDirection.doubleTurn,
      );

      expect(move.inverse, move);
    });
  });
}
