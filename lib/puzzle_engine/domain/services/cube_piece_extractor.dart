import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/cube_geometry.dart';
import 'package:cubo_magico/puzzle_engine/domain/geometry/vector3.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';

/// Extracts physical corner and edge pieces from a cube state.
///
/// The extractor uses the existing cube geometry to group facelets
/// that occupy the same three-dimensional position.
///
/// It does not determine whether a cube state is physically solvable.
class CubePieceExtractor {
  /// Creates a cube piece extractor.
  const CubePieceExtractor();

  /// Expected number of corner pieces in a standard 3x3 cube.
  static const int expectedCornerCount = 8;

  /// Expected number of edge pieces in a standard 3x3 cube.
  static const int expectedEdgeCount = 12;

  /// Extracts all corner pieces from [cube].
  List<CubePiece> extractCorners(Cube cube) {
    return List.unmodifiable(
      _extract(cube).where((piece) => piece.type == CubePieceType.corner),
    );
  }

  /// Extracts all edge pieces from [cube].
  List<CubePiece> extractEdges(Cube cube) {
    return List.unmodifiable(
      _extract(cube).where((piece) => piece.type == CubePieceType.edge),
    );
  }

  /// Extracts all corner and edge pieces from [cube].
  ///
  /// Corners are returned first, followed by edges.
  List<CubePiece> extractAll(Cube cube) {
    final pieces = _extract(cube);

    final corners = pieces.where((piece) => piece.type == CubePieceType.corner);

    final edges = pieces.where((piece) => piece.type == CubePieceType.edge);

    return List.unmodifiable([...corners, ...edges]);
  }

  /// Groups facelets by their three-dimensional position.
  List<CubePiece> _extract(Cube cube) {
    final geometry = CubeGeometry.allFacelets;
    final facelets = cube.facelets;

    if (geometry.length != Cube.totalFacelets ||
        facelets.length != Cube.totalFacelets) {
      throw StateError(
        'Cube geometry and cube state must contain exactly '
        '${Cube.totalFacelets} facelets.',
      );
    }

    final groupedFacelets = <Vector3, Map<CubeFace, dynamic>>{};

    for (var index = 0; index < geometry.length; index++) {
      final position = geometry[index].position;
      final face = CubeFace.values[index ~/ 9];
      final color = facelets[index];

      groupedFacelets.putIfAbsent(position, () => {});
      groupedFacelets[position]![face] = color;
    }

    final pieces = <CubePiece>[];

    for (final entry in groupedFacelets.entries) {
      final stickerCount = entry.value.length;

      final CubePieceType? type = switch (stickerCount) {
        3 => CubePieceType.corner,
        2 => CubePieceType.edge,
        _ => null,
      };

      if (type == null) {
        continue;
      }

      pieces.add(
        CubePiece(
          type: type,
          position: entry.key,
          stickers: {
            for (final sticker in entry.value.entries)
              sticker.key: sticker.value,
          },
        ),
      );
    }

    final cornerCount = pieces
        .where((piece) => piece.type == CubePieceType.corner)
        .length;

    final edgeCount = pieces
        .where((piece) => piece.type == CubePieceType.edge)
        .length;

    if (cornerCount != expectedCornerCount || edgeCount != expectedEdgeCount) {
      throw StateError(
        'Unexpected cube geometry: found $cornerCount corners '
        'and $edgeCount edges.',
      );
    }

    return List.unmodifiable(pieces);
  }
}
