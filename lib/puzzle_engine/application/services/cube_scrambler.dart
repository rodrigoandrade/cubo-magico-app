import 'dart:math';

import '../../domain/value_objects/cube_face.dart';
import '../../domain/value_objects/cube_move.dart';

/// Generates random sequences of cube moves for scrambling a puzzle.
///
/// This service is independent of the cube state and does not mutate
/// the cube. Generated moves can be applied using a move engine.
///
/// The generator prevents consecutive moves from targeting the same
/// face, reducing redundant movements.
///
/// Example:
/// ```dart
/// final scrambler = CubeScrambler();
/// final moves = scrambler.generate(length: 20);
/// ```
class CubeScrambler {
  /// The default number of moves generated for a scramble.
  static const int defaultLength = 20;

  /// The source of randomness used to generate cube moves.
  final Random _random;

  /// Creates a [CubeScrambler].
  ///
  /// An optional [random] instance can be provided to make scramble
  /// generation deterministic and reproducible.
  ///
  /// Example:
  /// ```dart
  /// final scrambler = CubeScrambler(
  ///   random: Random(42),
  /// );
  /// ```
  CubeScrambler({Random? random}) : _random = random ?? Random();

  /// Generates an immutable sequence of random cube moves.
  ///
  /// The [length] parameter determines the number of moves.
  /// It defaults to [defaultLength].
  ///
  /// Consecutive moves are never generated for the same face.
  ///
  /// Throws an [ArgumentError] when [length] is negative.
  ///
  /// A length of zero returns an empty immutable list.
  ///
  /// Example:
  /// ```dart
  /// final moves = scrambler.generate(length: 25);
  /// ```
  List<CubeMove> generate({int length = defaultLength}) {
    if (length < 0) {
      throw ArgumentError.value(
        length,
        'length',
        'Scramble length must be greater than or equal to zero.',
      );
    }

    final moves = <CubeMove>[];

    CubeFace? previousFace;

    for (var index = 0; index < length; index++) {
      final face = _generateFace(previousFace);
      final direction = _generateDirection();

      moves.add(CubeMove(face: face, direction: direction));

      previousFace = face;
    }

    return List<CubeMove>.unmodifiable(moves);
  }

  /// Generates a random face different from the previous face.
  ///
  /// This prevents redundant sequences such as:
  ///
  /// ```text
  /// R R'
  /// U U
  /// F2 F
  /// ```
  CubeFace _generateFace(CubeFace? previousFace) {
    final availableFaces = CubeFace.values
        .where((face) => face != previousFace)
        .toList(growable: false);

    return availableFaces[_random.nextInt(availableFaces.length)];
  }

  /// Generates a random direction supported by the puzzle engine.
  ///
  /// All available directions have the same probability of being
  /// selected.
  MoveDirection _generateDirection() {
    final directions = MoveDirection.values;

    return directions[_random.nextInt(directions.length)];
  }
}
