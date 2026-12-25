import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_scrambler.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';

void main() {
  group('CubeScrambler', () {
    group('generate', () {
      test('should generate 20 moves by default', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate();

        expect(moves, hasLength(20));
      });

      test('should generate the requested number of moves', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate(length: 25);

        expect(moves, hasLength(25));
      });

      test('should generate a single move', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate(length: 1);

        expect(moves, hasLength(1));
      });

      test('should generate an empty list when length is zero', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate(length: 0);

        expect(moves, isEmpty);
      });

      test('should throw ArgumentError when length is negative', () {
        final scrambler = CubeScrambler();

        expect(() => scrambler.generate(length: -1), throwsArgumentError);
      });

      test('should generate only valid cube moves', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate(length: 100);

        for (final move in moves) {
          expect(move, isA<CubeMove>());
          expect(CubeFace.values, contains(move.face));
          expect(MoveDirection.values, contains(move.direction));
        }
      });

      test('should not generate consecutive moves on the same face', () {
        final scrambler = CubeScrambler(random: Random(42));

        final moves = scrambler.generate(length: 100);

        for (var index = 1; index < moves.length; index++) {
          expect(
            moves[index].face,
            isNot(equals(moves[index - 1].face)),
            reason:
                'Moves at positions ${index - 1} and $index '
                'must not target the same face.',
          );
        }
      });

      test('should prevent consecutive equal faces across multiple seeds', () {
        for (var seed = 0; seed < 100; seed++) {
          final scrambler = CubeScrambler(random: Random(seed));

          final moves = scrambler.generate(length: 100);

          for (var index = 1; index < moves.length; index++) {
            expect(
              moves[index].face,
              isNot(equals(moves[index - 1].face)),
              reason: 'Consecutive equal faces found with seed $seed.',
            );
          }
        }
      });

      test('should generate identical moves with the same seed', () {
        final scrambler1 = CubeScrambler(random: Random(42));

        final scrambler2 = CubeScrambler(random: Random(42));

        final moves1 = scrambler1.generate(length: 20);
        final moves2 = scrambler2.generate(length: 20);

        expect(moves1, equals(moves2));
      });

      test('should generate different moves with different seeds', () {
        final scrambler1 = CubeScrambler(random: Random(42));

        final scrambler2 = CubeScrambler(random: Random(99));

        final moves1 = scrambler1.generate(length: 20);
        final moves2 = scrambler2.generate(length: 20);

        expect(moves1, isNot(equals(moves2)));
      });

      test('should generate a new sequence on each invocation', () {
        final scrambler = CubeScrambler(random: Random(42));

        final firstMoves = scrambler.generate(length: 20);
        final secondMoves = scrambler.generate(length: 20);

        expect(firstMoves, isNot(equals(secondMoves)));
      });

      test('should return an immutable list of moves', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate(length: 10);

        expect(() => moves.clear(), throwsUnsupportedError);
      });

      test('should return an immutable empty list', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate(length: 0);

        expect(() => moves.clear(), throwsUnsupportedError);
      });

      test('should not allow adding moves to the generated list', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate(length: 10);

        expect(() => moves.add(moves.first), throwsUnsupportedError);
      });

      test('should not allow replacing moves in the generated list', () {
        final scrambler = CubeScrambler();

        final moves = scrambler.generate(length: 10);

        expect(() => moves[0] = moves[1], throwsUnsupportedError);
      });

      test('should support generating a large sequence of moves', () {
        final scrambler = CubeScrambler(random: Random(42));

        final moves = scrambler.generate(length: 1000);

        expect(moves, hasLength(1000));
      });

      test('should generate all available faces across multiple seeds', () {
        final generatedFaces = <CubeFace>{};

        for (var seed = 0; seed < 50; seed++) {
          final scrambler = CubeScrambler(random: Random(seed));

          final moves = scrambler.generate(length: 20);

          generatedFaces.addAll(moves.map((move) => move.face));
        }

        expect(generatedFaces, containsAll(CubeFace.values));
      });

      test(
        'should generate all available directions across multiple seeds',
        () {
          final generatedDirections = <MoveDirection>{};

          for (var seed = 0; seed < 50; seed++) {
            final scrambler = CubeScrambler(random: Random(seed));

            final moves = scrambler.generate(length: 20);

            generatedDirections.addAll(moves.map((move) => move.direction));
          }

          expect(generatedDirections, containsAll(MoveDirection.values));
        },
      );
    });

    group('CubeMoveEngine integration', () {
      test('should apply a generated scramble to a solved cube', () {
        final scrambler = CubeScrambler(random: Random(42));

        final engine = CubeMoveEngine();
        final cube = Cube.solved();

        final moves = scrambler.generate(length: 20);

        final scrambledCube = engine.applyMoves(cube, moves);

        expect(scrambledCube, isNot(equals(cube)));
      });

      test('should not modify the original cube', () {
        final scrambler = CubeScrambler(random: Random(42));

        final engine = CubeMoveEngine();
        final cube = Cube.solved();
        final originalFacelets = List.of(cube.facelets);

        final moves = scrambler.generate(length: 20);

        engine.applyMoves(cube, moves);

        expect(cube.facelets, equals(originalFacelets));
      });

      test('should preserve the cube when scramble is empty', () {
        final scrambler = CubeScrambler();

        final engine = CubeMoveEngine();
        final cube = Cube.solved();

        final moves = scrambler.generate(length: 0);

        final result = engine.applyMoves(cube, moves);

        expect(result, equals(cube));
      });

      test('should produce equivalent cubes using the same seed', () {
        final scrambler1 = CubeScrambler(random: Random(42));

        final scrambler2 = CubeScrambler(random: Random(42));

        final engine = CubeMoveEngine();
        final cube = Cube.solved();

        final moves1 = scrambler1.generate(length: 20);
        final moves2 = scrambler2.generate(length: 20);

        final result1 = engine.applyMoves(cube, moves1);
        final result2 = engine.applyMoves(cube, moves2);

        expect(result1, equals(result2));
      });
    });
  });
}
