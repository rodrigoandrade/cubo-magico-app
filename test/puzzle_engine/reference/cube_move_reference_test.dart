import 'package:flutter_test/flutter_test.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_move_engine.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';

/// Independent reference cycles in source-to-destination order.
///
/// Each row is a clockwise cycle as viewed from outside the face.
/// The tables encode the face-net convention, not engine rotation logic.
const _clockwiseCycles = <CubeFace, List<List<int>>>{
  CubeFace.up: [
    [0, 2, 8, 6],
    [1, 5, 7, 3],
    [18, 45, 27, 36],
    [19, 46, 28, 37],
    [20, 47, 29, 38],
  ],
  CubeFace.down: [
    [9, 11, 17, 15],
    [10, 14, 16, 12],
    [24, 42, 33, 51],
    [25, 43, 34, 52],
    [26, 44, 35, 53],
  ],
  CubeFace.left: [
    [0, 36, 9, 53],
    [3, 39, 12, 50],
    [6, 42, 15, 47],
    [18, 20, 26, 24],
    [19, 23, 25, 21],
  ],
  CubeFace.right: [
    [2, 51, 11, 38],
    [5, 48, 14, 41],
    [8, 45, 17, 44],
    [27, 29, 35, 33],
    [28, 32, 34, 30],
  ],
  CubeFace.front: [
    [6, 27, 11, 26],
    [7, 30, 10, 23],
    [8, 33, 9, 20],
    [36, 38, 44, 42],
    [37, 41, 43, 39],
  ],
  CubeFace.back: [
    [0, 24, 17, 29],
    [1, 21, 16, 32],
    [2, 18, 15, 35],
    [45, 47, 53, 51],
    [46, 50, 52, 48],
  ],
};

/// Applies explicit reference cycles without using production geometry.
Cube _reference(Cube cube, CubeFace face, int turns) {
  final result = cube.facelets.toList();
  final original = cube.facelets;
  for (final cycle in _clockwiseCycles[face]!) {
    for (var i = 0; i < cycle.length; i++) {
      result[cycle[(i + turns) % cycle.length]] = original[cycle[i]];
    }
  }
  return Cube(result);
}

/// Returns the conventional clockwise quarter-turn count.
int _turns(MoveDirection direction) => switch (direction) {
  MoveDirection.clockwise => 1,
  MoveDirection.counterClockwise => 3,
  MoveDirection.doubleTurn => 2,
};

CubeMove _move(CubeFace face, MoveDirection direction) =>
    CubeMove(face: face, direction: direction);

/// Builds a reproducible non-uniform facelet fixture.
///
/// This is a permutation probe, not necessarily a physically valid cube.
Cube _probe(int pattern) {
  final colors = CubeColor.values;
  return Cube(
    List.generate(54, (i) {
      final f = i ~/ 9;
      final p = i % 9;
      return colors[(p * (pattern + 1) + f * (pattern + 2) + p * p) % 6];
    }),
  );
}

/// Reports the exact facelet when a reference comparison fails.
void _expectFacelets(Cube actual, Cube expected, String label) {
  for (var i = 0; i < 54; i++) {
    expect(
      actual.facelets[i],
      expected.facelets[i],
      reason:
          '$label: index $i, face ${CubeFace.values[i ~/ 9].notation}, '
          'row ${(i % 9) ~/ 3}, column ${i % 3}',
    );
  }
}

void main() {
  const engine = CubeMoveEngine();

  group('Independent clockwise reference cycles', () {
    for (final face in CubeFace.values) {
      for (final direction in MoveDirection.values) {
        test('${face.notation} ${direction.name} matches reference', () {
          final input = _probe(1);
          final expected = _reference(input, face, _turns(direction));
          final actual = engine.applyMove(input, _move(face, direction));
          _expectFacelets(actual, expected, face.notation);
        });
      }
    }
  });

  group('Known algorithms', () {
    test('R U R inverse U inverse matches independent cycles', () {
      final moves = <CubeMove>[
        _move(CubeFace.right, MoveDirection.clockwise),
        _move(CubeFace.up, MoveDirection.clockwise),
        _move(CubeFace.right, MoveDirection.counterClockwise),
        _move(CubeFace.up, MoveDirection.counterClockwise),
      ];
      var expected = _probe(2);
      for (final move in moves) {
        expected = _reference(expected, move.face, _turns(move.direction));
      }
      _expectFacelets(
        engine.applyMoves(_probe(2), moves),
        expected,
        'algorithm',
      );
    });

    test('R U R inverse matches independent cycles', () {
      final moves = <CubeMove>[
        _move(CubeFace.right, MoveDirection.clockwise),
        _move(CubeFace.up, MoveDirection.clockwise),
        _move(CubeFace.right, MoveDirection.counterClockwise),
      ];
      var expected = _probe(2);
      for (final move in moves) {
        expected = _reference(expected, move.face, _turns(move.direction));
      }
      _expectFacelets(
        engine.applyMoves(_probe(2), moves),
        expected,
        'algorithm',
      );
    });

    test('F R U R inverse U inverse F inverse matches independent cycles', () {
      final moves = <CubeMove>[
        _move(CubeFace.front, MoveDirection.clockwise),
        _move(CubeFace.right, MoveDirection.clockwise),
        _move(CubeFace.up, MoveDirection.clockwise),
        _move(CubeFace.right, MoveDirection.counterClockwise),
        _move(CubeFace.up, MoveDirection.counterClockwise),
        _move(CubeFace.front, MoveDirection.counterClockwise),
      ];
      var expected = _probe(2);
      for (final move in moves) {
        expected = _reference(expected, move.face, _turns(move.direction));
      }
      _expectFacelets(
        engine.applyMoves(_probe(2), moves),
        expected,
        'algorithm',
      );
    });

    test('R double U double matches independent cycles', () {
      final moves = <CubeMove>[
        _move(CubeFace.right, MoveDirection.doubleTurn),
        _move(CubeFace.up, MoveDirection.doubleTurn),
      ];
      var expected = _probe(2);
      for (final move in moves) {
        expected = _reference(expected, move.face, _turns(move.direction));
      }
      _expectFacelets(
        engine.applyMoves(_probe(2), moves),
        expected,
        'algorithm',
      );
    });

    test('L F inverse D B matches independent cycles', () {
      final moves = <CubeMove>[
        _move(CubeFace.left, MoveDirection.clockwise),
        _move(CubeFace.front, MoveDirection.counterClockwise),
        _move(CubeFace.down, MoveDirection.clockwise),
        _move(CubeFace.back, MoveDirection.clockwise),
      ];
      var expected = _probe(2);
      for (final move in moves) {
        expected = _reference(expected, move.face, _turns(move.direction));
      }
      _expectFacelets(
        engine.applyMoves(_probe(2), moves),
        expected,
        'algorithm',
      );
    });
  });

  group('Reference permutation probes', () {
    for (final pattern in [0, 1, 2, 3]) {
      test('all 18 moves match reference on probe $pattern', () {
        final input = _probe(pattern);
        for (final face in CubeFace.values) {
          for (final direction in MoveDirection.values) {
            final actual = engine.applyMove(input, _move(face, direction));
            final expected = _reference(input, face, _turns(direction));
            _expectFacelets(
              actual,
              expected,
              '${face.notation} ${direction.name}',
            );
          }
        }
      });
    }
  });
}
