import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';

void main() {
  group('CubeMoveEngine', () {
    late CubeMoveEngine engine;

    setUp(() {
      engine = const CubeMoveEngine();
    });

    group('applyMove', () {
      test('should return a solved cube after applying an inverse pair', () {
        final cube = Cube.solved();

        for (final face in CubeFace.values) {
          final move = CubeMove(face: face, direction: MoveDirection.clockwise);

          final inverse = move.inverse;

          final result = engine.applyMoves(cube, [move, inverse]);

          expect(result, equals(cube));
          expect(result.isSolved, isTrue);
        }
      });

      test('should restore the cube after four clockwise turns', () {
        final cube = Cube.solved();

        for (final face in CubeFace.values) {
          final move = CubeMove(face: face, direction: MoveDirection.clockwise);

          final result = engine.applyMoves(cube, [move, move, move, move]);

          expect(result, equals(cube));
        }
      });

      test('should apply a double turn correctly', () {
        final cube = Cube.solved();

        for (final face in CubeFace.values) {
          final clockwise = CubeMove(
            face: face,
            direction: MoveDirection.clockwise,
          );

          final doubleTurn = CubeMove(
            face: face,
            direction: MoveDirection.doubleTurn,
          );

          final expected = engine.applyMoves(cube, [clockwise, clockwise]);

          final actual = engine.applyMove(cube, doubleTurn);

          expect(actual, equals(expected));
        }
      });

      test('should produce a different cube after a single move', () {
        final cube = Cube.solved();

        final move = CubeMove(
          face: CubeFace.right,
          direction: MoveDirection.clockwise,
        );

        final result = engine.applyMove(cube, move);

        expect(result, isNot(equals(cube)));
        expect(result.isSolved, isFalse);
      });

      test('should preserve the original cube after applying a move', () {
        final cube = Cube.solved();
        final originalFacelets = List.of(cube.facelets);

        final move = CubeMove(
          face: CubeFace.front,
          direction: MoveDirection.clockwise,
        );

        engine.applyMove(cube, move);

        expect(cube.facelets, equals(originalFacelets));
        expect(cube.isSolved, isTrue);
      });

      test('should preserve the number of stickers of each color', () {
        final cube = Cube.solved();

        final moves = [
          CubeMove(face: CubeFace.right, direction: MoveDirection.clockwise),
          CubeMove(
            face: CubeFace.up,
            direction: MoveDirection.counterClockwise,
          ),
          CubeMove(face: CubeFace.front, direction: MoveDirection.doubleTurn),
          CubeMove(face: CubeFace.left, direction: MoveDirection.clockwise),
        ];

        final result = engine.applyMoves(cube, moves);

        for (final color in CubeColor.values) {
          final originalCount = cube.facelets
              .where((facelet) => facelet == color)
              .length;

          final resultCount = result.facelets
              .where((facelet) => facelet == color)
              .length;

          expect(
            resultCount,
            equals(originalCount),
            reason: 'Color $color should preserve its sticker count.',
          );
        }
      });

      test('should keep all six center stickers fixed', () {
        final cube = Cube.solved();

        final moves = [
          CubeMove(face: CubeFace.right, direction: MoveDirection.clockwise),
          CubeMove(
            face: CubeFace.up,
            direction: MoveDirection.counterClockwise,
          ),
          CubeMove(face: CubeFace.front, direction: MoveDirection.doubleTurn),
        ];

        final result = engine.applyMoves(cube, moves);

        for (final face in CubeFace.values) {
          expect(
            result.colorAt(face, 1, 1),
            equals(face.centerColor),
            reason: 'Center sticker of $face should remain unchanged.',
          );
        }
      });

      test('should preserve all facelet positions without losing stickers', () {
        final cube = Cube.solved();

        final moves = [
          CubeMove(face: CubeFace.right, direction: MoveDirection.clockwise),
          CubeMove(face: CubeFace.up, direction: MoveDirection.clockwise),
          CubeMove(
            face: CubeFace.front,
            direction: MoveDirection.counterClockwise,
          ),
        ];

        final result = engine.applyMoves(cube, moves);

        expect(result.facelets.length, equals(54));
        expect(result.facelets.toSet().length, equals(6));
      });
    });

    group('applyMoves', () {
      test('should return the original cube when the move list is empty', () {
        final cube = Cube.solved();

        final result = engine.applyMoves(cube, []);

        expect(result, equals(cube));
      });

      test('should apply moves sequentially', () {
        final cube = Cube.solved();

        final firstMove = CubeMove(
          face: CubeFace.right,
          direction: MoveDirection.clockwise,
        );

        final secondMove = CubeMove(
          face: CubeFace.up,
          direction: MoveDirection.counterClockwise,
        );

        final sequentialResult = engine.applyMoves(cube, [
          firstMove,
          secondMove,
        ]);

        final individualResult = engine.applyMove(
          engine.applyMove(cube, firstMove),
          secondMove,
        );

        expect(sequentialResult, equals(individualResult));
      });

      test(
        'should restore the cube after applying a sequence and its inverse',
        () {
          final cube = Cube.solved();

          final moves = [
            CubeMove(face: CubeFace.right, direction: MoveDirection.clockwise),
            CubeMove(
              face: CubeFace.up,
              direction: MoveDirection.counterClockwise,
            ),
            CubeMove(face: CubeFace.front, direction: MoveDirection.doubleTurn),
            CubeMove(face: CubeFace.left, direction: MoveDirection.clockwise),
          ];

          final inverseMoves = moves.reversed
              .map((move) => move.inverse)
              .toList();

          final result = engine.applyMoves(cube, [...moves, ...inverseMoves]);

          expect(result, equals(cube));
          expect(result.isSolved, isTrue);
        },
      );
    });
  });
}
