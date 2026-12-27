import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_physical_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';

const engine = CubeMoveEngine();
const seed = 20261226;

/// Generates a reproducible legal move sequence.
List<CubeMove> randomMoves(int seed, int length) {
  final r = Random(seed);
  return List.generate(
    length,
    (_) => CubeMove(
      face: CubeFace.values[r.nextInt(CubeFace.values.length)],
      direction: MoveDirection.values[r.nextInt(MoveDirection.values.length)],
    ),
  );
}

/// Creates a deterministic reachable state.
Cube state(int seed) => engine.applyMoves(Cube.solved(), randomMoves(seed, 20));

/// Applies the same move repeatedly.
Cube repeat(Cube c, CubeMove m, int n) =>
    engine.applyMoves(c, List.filled(n, m));

/// Counts stickers by color.
Map<CubeColor, int> colors(Cube c) => {
  for (final color in CubeColor.values)
    color: c.facelets.where((s) => s == color).length,
};

/// Checks the six fixed centers.
void centers(Cube c) {
  for (final f in CubeFace.values) {
    expect(c.colorAt(f, 1, 1), f.centerColor, reason: 'Center: $f');
  }
}

void main() {
  group('Cube move algebra', () {
    for (final f in CubeFace.values) {
      final cw = CubeMove(face: f, direction: MoveDirection.clockwise);
      final ccw = CubeMove(face: f, direction: MoveDirection.counterClockwise);
      final half = CubeMove(face: f, direction: MoveDirection.doubleTurn);

      test('${f.notation}: four clockwise turns restore any state', () {
        for (var i = 0; i < 20; i++) {
          final c = state(seed + i);
          expect(repeat(c, cw, 4), c, reason: 'seed ${seed + i}');
        }
      });
      test('${f.notation}: four counterclockwise turns restore any state', () {
        for (var i = 0; i < 20; i++) {
          final c = state(seed + i);
          expect(repeat(c, ccw, 4), c);
        }
      });
      test('${f.notation}: clockwise inverse restores state', () {
        for (var i = 0; i < 20; i++) {
          final c = state(seed + i);
          expect(engine.applyMoves(c, [cw, cw.inverse]), c);
        }
      });
      test('${f.notation}: counterclockwise inverse restores state', () {
        for (var i = 0; i < 20; i++) {
          final c = state(seed + i);
          expect(engine.applyMoves(c, [ccw, ccw.inverse]), c);
        }
      });
      test('${f.notation}: half turn equals two quarter turns', () {
        for (var i = 0; i < 20; i++) {
          final c = state(seed + i);
          final expected = engine.applyMove(c, half);
          expect(repeat(c, cw, 2), expected);
          expect(repeat(c, ccw, 2), expected);
          expect(half.inverse, half);
        }
      });
      test('${f.notation}: two half turns restore state', () {
        for (var i = 0; i < 20; i++) {
          final c = state(seed + i);
          expect(repeat(c, half, 2), c);
        }
      });
      test('${f.notation}: all directions preserve colors and centers', () {
        for (var i = 0; i < 20; i++) {
          final c = state(seed + i);
          for (final m in [cw, ccw, half]) {
            final result = engine.applyMove(c, m);
            expect(colors(result), colors(c));
            expect(result.facelets.length, Cube.totalFacelets);
            centers(result);
          }
        }
      });
    }
  });

  group('Randomized cube properties', () {
    test('inverse sequences restore arbitrary states', () {
      for (var i = 0; i < 100; i++) {
        final c = state(seed + i);
        final moves = randomMoves(seed + 1000 + i, 25);
        final inverse = moves.reversed.map((m) => m.inverse).toList();
        expect(engine.applyMoves(c, [...moves, ...inverse]), c);
      }
    });
    test('batch execution equals sequential execution', () {
      for (var i = 0; i < 100; i++) {
        final c = state(seed + i);
        final moves = randomMoves(seed + 2000 + i, 25);
        var sequential = c;
        for (final m in moves) {
          sequential = engine.applyMove(sequential, m);
        }
        expect(engine.applyMoves(c, moves), sequential);
      }
    });
    test('legal sequences preserve physical validity', () {
      final validator = CubePhysicalValidator();
      for (var i = 0; i < 100; i++) {
        final c = engine.applyMoves(
          Cube.solved(),
          randomMoves(seed + 3000 + i, 30),
        );
        final result = validator.validate(c);
        expect(
          result.isValid,
          isTrue,
          reason: 'seed ${seed + 3000 + i}: ${result.errors}',
        );
      }
    });
    test('random sequences preserve nine stickers per color', () {
      for (var i = 0; i < 100; i++) {
        final c = state(seed + i);
        for (final color in CubeColor.values) {
          expect(colors(c)[color], 9);
        }
      }
    });
    test('random sequences preserve fixed centers', () {
      for (var i = 0; i < 100; i++) {
        centers(state(seed + i));
      }
    });
    test('fixed seeds reproduce moves and states', () {
      final a = randomMoves(seed, 50);
      final b = randomMoves(seed, 50);
      expect(a, b);
      expect(
        engine.applyMoves(Cube.solved(), a),
        engine.applyMoves(Cube.solved(), b),
      );
    });
    test('empty sequences preserve arbitrary states', () {
      for (var i = 0; i < 100; i++) {
        final c = state(seed + i);
        expect(engine.applyMoves(c, []), c);
      }
    });
    test('moves never mutate the input cube', () {
      for (var i = 0; i < 100; i++) {
        final c = state(seed + i);
        final before = List<CubeColor>.of(c.facelets);
        final result = engine.applyMoves(c, randomMoves(seed + 4000 + i, 20));
        expect(c.facelets, before);
        expect(identical(result, c), isFalse);
      }
    });
    test('one thousand random sequences preserve basic invariants', () {
      for (var i = 0; i < 1000; i++) {
        final s = seed + 5000 + i;
        final c = engine.applyMoves(Cube.solved(), randomMoves(s, 10));
        expect(c.facelets.length, 54, reason: 'seed $s');
        for (final color in CubeColor.values) {
          expect(colors(c)[color], 9, reason: 'seed $s, color $color');
        }
        centers(c);
      }
    });
    test('opposite faces commute on arbitrary states', () {
      const pairs = [
        [CubeFace.up, CubeFace.down],
        [CubeFace.left, CubeFace.right],
        [CubeFace.front, CubeFace.back],
      ];
      for (var i = 0; i < 100; i++) {
        final c = state(seed + i);
        for (final pair in pairs) {
          for (final d in MoveDirection.values) {
            final a = CubeMove(face: pair[0], direction: d);
            final b = CubeMove(face: pair[1], direction: d);
            expect(engine.applyMoves(c, [a, b]), engine.applyMoves(c, [b, a]));
          }
        }
      }
    });
  });
}
