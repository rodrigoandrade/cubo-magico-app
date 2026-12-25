
import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_notation_parser.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';

void main() {
  group('CubeNotationParser', () {
    late CubeNotationParser parser;

    setUp(() {
      parser = const CubeNotationParser();
    });

    group('parseMove', () {
      test('should parse all six faces correctly', () {
        const faces = {
          'U': CubeFace.up,
          'D': CubeFace.down,
          'L': CubeFace.left,
          'R': CubeFace.right,
          'F': CubeFace.front,
          'B': CubeFace.back,
        };

        for (final entry in faces.entries) {
          final move = parser.parseMove(entry.key);

          expect(
            move.face,
            equals(entry.value),
            reason: '${entry.key} should represent ${entry.value}.',
          );
        }
      });

      test('should parse all six clockwise moves', () {
        for (final symbol in ['U', 'D', 'L', 'R', 'F', 'B']) {
          final move = parser.parseMove(symbol);

          expect(
            move.direction,
            equals(MoveDirection.clockwise),
            reason: '$symbol should be clockwise.',
          );
        }
      });

      test('should parse all six counterclockwise moves', () {
        for (final symbol in ['U', 'D', 'L', 'R', 'F', 'B']) {
          final move = parser.parseMove("$symbol'");

          expect(
            move.direction,
            equals(MoveDirection.counterClockwise),
            reason: "$symbol' should be counterclockwise.",
          );
        }
      });

      test('should parse all six double turns', () {
        for (final symbol in ['U', 'D', 'L', 'R', 'F', 'B']) {
          final move = parser.parseMove('${symbol}2');

          expect(
            move.direction,
            equals(MoveDirection.doubleTurn),
            reason: '${symbol}2 should be a double turn.',
          );
        }
      });

      test('should parse all 18 basic move combinations', () {
        const faces = {
          'U': CubeFace.up,
          'D': CubeFace.down,
          'L': CubeFace.left,
          'R': CubeFace.right,
          'F': CubeFace.front,
          'B': CubeFace.back,
        };

        const directions = {
          '': MoveDirection.clockwise,
          "'": MoveDirection.counterClockwise,
          '2': MoveDirection.doubleTurn,
        };

        for (final face in faces.entries) {
          for (final direction in directions.entries) {
            final notation = '${face.key}${direction.key}';
            final move = parser.parseMove(notation);

            expect(move.face, equals(face.value));
            expect(move.direction, equals(direction.value));
          }
        }
      });

      test('should throw FormatException for invalid face', () {
        expect(
          () => parser.parseMove('X'),
          throwsFormatException,
        );
      });

      test('should reject lowercase notation', () {
        expect(
          () => parser.parseMove('r'),
          throwsFormatException,
        );
      });

      test('should reject invalid numeric suffixes', () {
        for (final notation in ['R0', 'R1', 'R3', 'U4']) {
          expect(
            () => parser.parseMove(notation),
            throwsFormatException,
            reason: '$notation should be invalid.',
          );
        }
      });

      test('should reject repeated or mixed suffixes', () {
        for (final notation in ["R''", "R2'", "R'2", 'R22']) {
          expect(
            () => parser.parseMove(notation),
            throwsFormatException,
            reason: '$notation should be invalid.',
          );
        }
      });

      test('should reject empty or whitespace-only moves', () {
        for (final notation in ['', ' ', '\t', '\n']) {
          expect(
            () => parser.parseMove(notation),
            throwsFormatException,
          );
        }
      });

      test('should reject multiple moves in a single token', () {
        expect(
          () => parser.parseMove('R U'),
          throwsFormatException,
        );
      });
    });

    group('parse', () {
      test('should parse a single move', () {
        final moves = parser.parse('R');

        expect(moves, hasLength(1));
        expect(moves.first.face, equals(CubeFace.right));
        expect(
          moves.first.direction,
          equals(MoveDirection.clockwise),
        );
      });

      test('should parse the sexy move algorithm', () {
        final moves = parser.parse("R U R' U'");

        expect(moves, hasLength(4));

        expect(
          moves.map((move) => move.face).toList(),
          equals([
            CubeFace.right,
            CubeFace.up,
            CubeFace.right,
            CubeFace.up,
          ]),
        );

        expect(
          moves.map((move) => move.direction).toList(),
          equals([
            MoveDirection.clockwise,
            MoveDirection.clockwise,
            MoveDirection.counterClockwise,
            MoveDirection.counterClockwise,
          ]),
        );
      });

      test('should preserve the original order of moves', () {
        final moves = parser.parse("F R U2 L' D B");

        expect(
          moves.map((move) => move.face).toList(),
          equals([
            CubeFace.front,
            CubeFace.right,
            CubeFace.up,
            CubeFace.left,
            CubeFace.down,
            CubeFace.back,
          ]),
        );

        expect(
          moves.map((move) => move.direction).toList(),
          equals([
            MoveDirection.clockwise,
            MoveDirection.clockwise,
            MoveDirection.doubleTurn,
            MoveDirection.counterClockwise,
            MoveDirection.clockwise,
            MoveDirection.clockwise,
          ]),
        );
      });

      test('should ignore multiple spaces between moves', () {
        final moves = parser.parse("R    U   R'    U'");

        expect(moves, hasLength(4));
        expect(
          moves.map((move) => move.face).toList(),
          equals([
            CubeFace.right,
            CubeFace.up,
            CubeFace.right,
            CubeFace.up,
          ]),
        );
      });

      test('should support tabs and line breaks', () {
        final moves = parser.parse("R\tU\nR'\r\nU'");

        expect(moves, hasLength(4));
        expect(moves[0].face, equals(CubeFace.right));
        expect(moves[1].face, equals(CubeFace.up));
        expect(moves[2].face, equals(CubeFace.right));
        expect(moves[3].face, equals(CubeFace.up));
      });

      test('should ignore leading and trailing whitespace', () {
        final moves = parser.parse("   R U F2   ");

        expect(moves, hasLength(3));
        expect(moves.first.face, equals(CubeFace.right));
        expect(moves.last.face, equals(CubeFace.front));
        expect(
          moves.last.direction,
          equals(MoveDirection.doubleTurn),
        );
      });

      test('should return an empty list for empty notation', () {
        final moves = parser.parse('');

        expect(moves, isEmpty);
      });

      test('should return an empty list for whitespace-only notation', () {
        final moves = parser.parse('   \t\n  ');

        expect(moves, isEmpty);
      });

      test('should return an immutable list', () {
        final moves = parser.parse('R U');

        final extraMove = CubeMove(
          face: CubeFace.front,
          direction: MoveDirection.clockwise,
        );

        expect(
          () => moves.add(extraMove),
          throwsUnsupportedError,
        );

        expect(
          () => moves.clear(),
          throwsUnsupportedError,
        );

        expect(moves, hasLength(2));
      });

      test('should throw FormatException for an invalid algorithm', () {
        expect(
          () => parser.parse('R U X F'),
          throwsFormatException,
        );
      });

      test('should reject unsupported advanced notation', () {
        const invalidAlgorithms = [
          'R U M',
          'Rw U',
          'x y z',
          '(R U)',
          "RUR'",
          'R U F3',
        ];

        for (final notation in invalidAlgorithms) {
          expect(
            () => parser.parse(notation),
            throwsFormatException,
            reason: '$notation is not supported by this parser.',
          );
        }
      });

      test('should identify the position of an invalid token', () {
        const notation = 'R U X F';

        try {
          parser.parse(notation);
          fail('Expected a FormatException.');
        } on FormatException catch (exception) {
          expect(exception.source, equals(notation));
          expect(exception.offset, equals(4));
          expect(exception.message, contains('X'));
        }
      });
    });

    group('integration with CubeMoveEngine', () {
      test('should execute a parsed algorithm on a solved cube', () {
        const engine = CubeMoveEngine();

        final cube = Cube.solved();
        final moves = parser.parse("R U R' U'");

        final result = engine.applyMoves(cube, moves);

        expect(result.isSolved, isFalse);
        expect(result, isNot(equals(cube)));
        expect(cube.isSolved, isTrue);
      });

      test('should restore the cube with an algorithm and its inverse', () {
        const engine = CubeMoveEngine();

        final cube = Cube.solved();

        final moves = parser.parse("R U F2 L' D B");
        final inverseMoves =
            moves.reversed.map((move) => move.inverse).toList();

        final scrambled = engine.applyMoves(cube, moves);
        final restored = engine.applyMoves(
          scrambled,
          inverseMoves,
        );

        expect(scrambled.isSolved, isFalse);
        expect(restored, equals(cube));
        expect(restored.isSolved, isTrue);
      });

      test('should restore the cube after six sexy moves', () {
        const engine = CubeMoveEngine();

        final cube = Cube.solved();
        final algorithm = parser.parse("R U R' U'");

        final moves = <CubeMove>[];

        for (var i = 0; i < 6; i++) {
          moves.addAll(algorithm);
        }

        final result = engine.applyMoves(cube, moves);

        expect(result, equals(cube));
        expect(result.isSolved, isTrue);
      });

      test('should preserve cube state for an empty algorithm', () {
        const engine = CubeMoveEngine();

        final cube = Cube.solved();
        final moves = parser.parse('');

        final result = engine.applyMoves(cube, moves);

        expect(result, equals(cube));
        expect(result.isSolved, isTrue);
      });
    });
  });
}
