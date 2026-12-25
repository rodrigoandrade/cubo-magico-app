import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_notation_formatter.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_notation_parser.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_scrambler.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';

void main() {
  group('CubeNotationFormatter', () {
    const formatter = CubeNotationFormatter();
    const parser = CubeNotationParser();

    CubeMove move(CubeFace face, MoveDirection direction) {
      return CubeMove(face: face, direction: direction);
    }

    group('formatMove', () {
      final cases = <(CubeFace, MoveDirection, String)>[
        (CubeFace.up, MoveDirection.clockwise, 'U'),
        (CubeFace.up, MoveDirection.counterClockwise, "U'"),
        (CubeFace.up, MoveDirection.doubleTurn, 'U2'),

        (CubeFace.down, MoveDirection.clockwise, 'D'),
        (CubeFace.down, MoveDirection.counterClockwise, "D'"),
        (CubeFace.down, MoveDirection.doubleTurn, 'D2'),

        (CubeFace.left, MoveDirection.clockwise, 'L'),
        (CubeFace.left, MoveDirection.counterClockwise, "L'"),
        (CubeFace.left, MoveDirection.doubleTurn, 'L2'),

        (CubeFace.right, MoveDirection.clockwise, 'R'),
        (CubeFace.right, MoveDirection.counterClockwise, "R'"),
        (CubeFace.right, MoveDirection.doubleTurn, 'R2'),

        (CubeFace.front, MoveDirection.clockwise, 'F'),
        (CubeFace.front, MoveDirection.counterClockwise, "F'"),
        (CubeFace.front, MoveDirection.doubleTurn, 'F2'),

        (CubeFace.back, MoveDirection.clockwise, 'B'),
        (CubeFace.back, MoveDirection.counterClockwise, "B'"),
        (CubeFace.back, MoveDirection.doubleTurn, 'B2'),
      ];

      for (final (face, direction, expected) in cases) {
        test('should format $face $direction as $expected', () {
          final result = formatter.formatMove(move(face, direction));

          expect(result, expected);
        });
      }
    });

    group('format sequences', () {
      test('should format a single move', () {
        final moves = [move(CubeFace.right, MoveDirection.clockwise)];

        expect(formatter.format(moves), 'R');
      });

      test('should format the sexy move algorithm', () {
        final moves = [
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.up, MoveDirection.clockwise),
          move(CubeFace.right, MoveDirection.counterClockwise),
          move(CubeFace.up, MoveDirection.counterClockwise),
        ];

        expect(formatter.format(moves), "R U R' U'");
      });

      test('should format the sledgehammer algorithm', () {
        final moves = [
          move(CubeFace.right, MoveDirection.counterClockwise),
          move(CubeFace.front, MoveDirection.clockwise),
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.front, MoveDirection.counterClockwise),
        ];

        expect(formatter.format(moves), "R' F R F'");
      });

      test('should format a sequence with double turns', () {
        final moves = [
          move(CubeFace.right, MoveDirection.doubleTurn),
          move(CubeFace.up, MoveDirection.doubleTurn),
          move(CubeFace.front, MoveDirection.doubleTurn),
        ];

        expect(formatter.format(moves), 'R2 U2 F2');
      });

      test('should format moves from all six faces', () {
        final moves = [
          move(CubeFace.up, MoveDirection.clockwise),
          move(CubeFace.down, MoveDirection.clockwise),
          move(CubeFace.left, MoveDirection.clockwise),
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.front, MoveDirection.clockwise),
          move(CubeFace.back, MoveDirection.clockwise),
        ];

        expect(formatter.format(moves), 'U D L R F B');
      });

      test('should preserve the original order of moves', () {
        final moves = [
          move(CubeFace.back, MoveDirection.clockwise),
          move(CubeFace.left, MoveDirection.counterClockwise),
          move(CubeFace.down, MoveDirection.doubleTurn),
          move(CubeFace.front, MoveDirection.clockwise),
          move(CubeFace.up, MoveDirection.counterClockwise),
          move(CubeFace.right, MoveDirection.doubleTurn),
        ];

        expect(formatter.format(moves), "B L' D2 F U' R2");
      });

      test('should format repeated moves without combining them', () {
        final moves = [
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.right, MoveDirection.clockwise),
        ];

        expect(formatter.format(moves), 'R R R R');
      });
    });

    group('edge cases', () {
      test('should return an empty string for an empty list', () {
        expect(formatter.format(<CubeMove>[]), isEmpty);
      });

      test('should return an empty string for an empty iterable', () {
        final moves = <CubeMove>[].where((_) => true);

        expect(formatter.format(moves), '');
      });

      test('should not add leading whitespace', () {
        final result = formatter.format(parser.parse('R U F'));

        expect(result.startsWith(' '), isFalse);
      });

      test('should not add trailing whitespace', () {
        final result = formatter.format(parser.parse('R U F'));

        expect(result.endsWith(' '), isFalse);
      });

      test('should use exactly one space between moves', () {
        final result = formatter.format(parser.parse('R U F D L B'));

        expect(result, 'R U F D L B');
        expect(result.contains('  '), isFalse);
      });

      test('should not add line breaks', () {
        final result = formatter.format(parser.parse('R U F D L B'));

        expect(result.contains('\n'), isFalse);
        expect(result.contains('\r'), isFalse);
      });

      test('should not modify the original list', () {
        final moves = [
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.up, MoveDirection.counterClockwise),
          move(CubeFace.front, MoveDirection.doubleTurn),
        ];

        final originalMoves = List<CubeMove>.of(moves);

        formatter.format(moves);

        expect(moves, originalMoves);
      });

      test('should accept an unmodifiable list', () {
        final moves = List<CubeMove>.unmodifiable([
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.up, MoveDirection.clockwise),
        ]);

        expect(formatter.format(moves), 'R U');
      });

      test('should accept a lazy iterable', () {
        final moves = [
          move(CubeFace.right, MoveDirection.clockwise),
          move(CubeFace.up, MoveDirection.clockwise),
          move(CubeFace.front, MoveDirection.clockwise),
        ].where((item) => item.face != CubeFace.up);

        expect(formatter.format(moves), 'R F');
      });

      test('should produce the same output on repeated calls', () {
        final moves = parser.parse("R U R' U'");

        final first = formatter.format(moves);
        final second = formatter.format(moves);

        expect(first, second);
      });
    });

    group('round-trip integration with CubeNotationParser', () {
      final cases = <String>[
        'U',
        "R'",
        'F2',
        "R U R' U'",
        "R2 U' F B2 L' D",
        'U D L R F B',
        "U' D' L' R' F' B'",
        'U2 D2 L2 R2 F2 B2',
        "R U R' U' F2 D2 L B'",
        '',
      ];

      for (final notation in cases) {
        test('should preserve notation: "$notation"', () {
          final moves = parser.parse(notation);

          final result = formatter.format(moves);

          expect(result, notation);
        });
      }

      test('should preserve every move after format and parse', () {
        final originalMoves = <CubeMove>[
          for (final face in CubeFace.values)
            for (final direction in MoveDirection.values) move(face, direction),
        ];

        final notation = formatter.format(originalMoves);

        final parsedMoves = parser.parse(notation);

        expect(parsedMoves, originalMoves);
      });

      test('should normalize multiple spaces', () {
        final moves = parser.parse('R    U     F2');

        expect(formatter.format(moves), 'R U F2');
      });

      test('should normalize tabs and line breaks', () {
        final moves = parser.parse('R\tU\nF2\r\nD');

        expect(formatter.format(moves), 'R U F2 D');
      });

      test('should preserve an empty sequence after round-trip', () {
        final notation = formatter.format(parser.parse(''));

        expect(notation, '');

        expect(parser.parse(notation), isEmpty);
      });
    });

    group('integration with CubeScrambler', () {
      test('should format the default scramble with 20 moves', () {
        final scrambler = CubeScrambler(random: Random(42));

        final moves = scrambler.generate();

        final notation = formatter.format(moves);

        expect(moves, hasLength(20));

        expect(notation.split(' '), hasLength(20));
      });

      test('should preserve scramble moves after round-trip', () {
        final scrambler = CubeScrambler(random: Random(42));

        final originalMoves = scrambler.generate();

        final notation = formatter.format(originalMoves);

        final parsedMoves = parser.parse(notation);

        expect(parsedMoves, originalMoves);
      });

      test('should format a custom scramble length', () {
        final scrambler = CubeScrambler(random: Random(100));

        final moves = scrambler.generate(length: 30);

        final notation = formatter.format(moves);

        expect(moves, hasLength(30));

        expect(notation.split(' '), hasLength(30));

        expect(parser.parse(notation), moves);
      });

      test('should format a zero-length scramble', () {
        final scrambler = CubeScrambler(random: Random(42));

        final moves = scrambler.generate(length: 0);

        expect(moves, isEmpty);

        expect(formatter.format(moves), '');
      });

      test('should format deterministic seeded scrambles equally', () {
        final firstScrambler = CubeScrambler(random: Random(42));

        final secondScrambler = CubeScrambler(random: Random(42));

        final first = formatter.format(firstScrambler.generate());

        final second = formatter.format(secondScrambler.generate());

        expect(first, second);
      });

      test('should format a long scramble', () {
        final scrambler = CubeScrambler(random: Random(123));

        final moves = scrambler.generate(length: 100);

        final notation = formatter.format(moves);

        expect(notation.split(' '), hasLength(100));

        expect(parser.parse(notation), moves);
      });
    });

    group('integration with CubeMoveEngine', () {
      test('should preserve the cube state after notation round-trip', () {
        const engine = CubeMoveEngine();

        final originalMoves = parser.parse("R U R' U' F2 D L B'");

        final notation = formatter.format(originalMoves);

        final parsedMoves = parser.parse(notation);

        final originalResult = engine.applyMoves(Cube.solved(), originalMoves);

        final roundTripResult = engine.applyMoves(Cube.solved(), parsedMoves);

        expect(roundTripResult.facelets, originalResult.facelets);
      });

      test('should preserve a scrambled cube state', () {
        const engine = CubeMoveEngine();

        final scrambler = CubeScrambler(random: Random(42));

        final scramble = scrambler.generate();

        final notation = formatter.format(scramble);

        final parsedMoves = parser.parse(notation);

        final directCube = engine.applyMoves(Cube.solved(), scramble);

        final notationCube = engine.applyMoves(Cube.solved(), parsedMoves);

        expect(notationCube.facelets, directCube.facelets);
      });

      test('should preserve a solved cube with an empty sequence', () {
        const engine = CubeMoveEngine();

        final notation = formatter.format(parser.parse(''));

        final result = engine.applyMoves(Cube.solved(), parser.parse(notation));

        expect(result.facelets, Cube.solved().facelets);
      });

      test('should preserve the state after formatting all basic moves', () {
        const engine = CubeMoveEngine();

        final moves = <CubeMove>[
          for (final face in CubeFace.values)
            for (final direction in MoveDirection.values) move(face, direction),
        ];

        final notation = formatter.format(moves);

        final directResult = engine.applyMoves(Cube.solved(), moves);

        final parsedResult = engine.applyMoves(
          Cube.solved(),
          parser.parse(notation),
        );

        expect(parsedResult.facelets, directResult.facelets);
      });
    });
  });
}
