import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_move.dart';

/// Converts cube moves into standard Singmaster notation.
class CubeNotationFormatter {
  /// Creates a cube notation formatter.
  const CubeNotationFormatter();

  /// Converts a single cube move into standard Singmaster notation.
  String formatMove(CubeMove move) {
    return move.notation;
  }

  /// Converts a sequence of cube moves into a notation string.
  ///
  /// Moves are separated by a single whitespace character.
  /// Returns an empty string when the sequence is empty.
  String format(Iterable<CubeMove> moves) {
    return moves.map(formatMove).join(' ');
  }
}
