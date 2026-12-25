
import '../../domain/value_objects/cube_face.dart';
import '../../domain/value_objects/cube_move.dart';

/// Parses Singmaster notation into cube moves.
///
/// Supported faces:
/// - U: Up
/// - D: Down
/// - L: Left
/// - R: Right
/// - F: Front
/// - B: Back
///
/// Supported directions:
/// - R: Clockwise
/// - R': Counterclockwise
/// - R2: Double turn
///
/// Example:
/// ```dart
/// const parser = CubeNotationParser();
///
/// final moves = parser.parse("R U R' U'");
/// ```
class CubeNotationParser {
  /// Creates a cube notation parser.
  const CubeNotationParser();

  /// Regular expression for a valid Singmaster move.
  ///
  /// A move contains a face followed by an optional direction suffix.
  static final RegExp _movePattern =
      RegExp(r"^[UDLRFB](?:'|2)?$");

  /// Parses an algorithm into an immutable list of cube moves.
  ///
  /// Moves must be separated by whitespace.
  ///
  /// Returns an empty list when [notation] is empty or contains
  /// only whitespace.
  ///
  /// Throws a [FormatException] when any move is invalid.
  List<CubeMove> parse(String notation) {
    if (notation.trim().isEmpty) {
      return const [];
    }

    final tokens = RegExp(r'\S+').allMatches(notation);

    final moves = <CubeMove>[];

    for (final token in tokens) {
      moves.add(
        parseMove(
          token.group(0)!,
          offset: token.start,
          source: notation,
        ),
      );
    }

    return List.unmodifiable(moves);
  }

  /// Parses a single Singmaster move.
  ///
  /// Examples:
  /// - R
  /// - U'
  /// - F2
  ///
  /// Throws a [FormatException] if [notation] is invalid.
  CubeMove parseMove(
    String notation, {
    int? offset,
    String? source,
  }) {
    if (!_movePattern.hasMatch(notation)) {
      throw FormatException(
        'Invalid cube move: "$notation". '
        'Expected U, D, L, R, F or B '
        'followed by an optional apostrophe or 2.',
        source ?? notation,
        offset ?? 0,
      );
    }

    final face = _parseFace(notation[0]);
    final direction = _parseDirection(notation);

    return CubeMove(
      face: face,
      direction: direction,
    );
  }

  /// Converts a Singmaster face symbol into a [CubeFace].
  CubeFace _parseFace(String symbol) {
    return switch (symbol) {
      'U' => CubeFace.up,
      'D' => CubeFace.down,
      'L' => CubeFace.left,
      'R' => CubeFace.right,
      'F' => CubeFace.front,
      'B' => CubeFace.back,
      _ => throw StateError(
          'Unsupported cube face: $symbol',
        ),
    };
  }

  /// Determines the direction from the notation suffix.
  ///
  /// No suffix means clockwise.
  /// An apostrophe means counterclockwise.
  /// The number 2 means a double turn.
  MoveDirection _parseDirection(String notation) {
    if (notation.endsWith("'")) {
      return MoveDirection.counterClockwise;
    }

    if (notation.endsWith('2')) {
      return MoveDirection.doubleTurn;
    }

    return MoveDirection.clockwise;
  }
}
