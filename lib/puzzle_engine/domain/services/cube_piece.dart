import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';

/// Defines the physical type of a Rubik's Cube piece.
enum CubePieceType {
  /// A corner piece with three stickers.
  corner,

  /// An edge piece with two stickers.
  edge,
}

/// Represents a physical corner or edge piece of a Rubik's Cube.
class CubePiece {
  /// Creates an immutable cube piece.
  CubePiece({
    required this.type,
    required this.position,
    required Map<CubeFace, CubeColor> stickers,
  }) : stickers = Map.unmodifiable(stickers) {
    final expectedStickerCount = switch (type) {
      CubePieceType.corner => 3,
      CubePieceType.edge => 2,
    };

    if (stickers.length != expectedStickerCount) {
      throw ArgumentError(
        'A ${type.name} piece must have '
        '$expectedStickerCount stickers.',
      );
    }
  }

  /// The physical type of this piece.
  final CubePieceType type;

  /// The piece position in the cube coordinate system.
  final Vector3 position;

  /// Maps each face containing this piece to its sticker color.
  final Map<CubeFace, CubeColor> stickers;

  /// Returns the colors of all stickers belonging to this piece.
  List<CubeColor> get colors => List.unmodifiable(stickers.values);

  /// Returns the number of stickers belonging to this piece.
  int get stickerCount => stickers.length;

  /// Returns the color on [face], or null if the piece does not touch it.
  CubeColor? colorOn(CubeFace face) => stickers[face];

  @override
  String toString() {
    return 'CubePiece('
        'type: ${type.name}, '
        'position: $position, '
        'stickers: $stickers)';
  }
}
