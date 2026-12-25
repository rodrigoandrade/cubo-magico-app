import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_result.dart';

/// Validates the orientation of the twelve edges of a standard 3x3 cube.
///
/// A physically reachable cube must satisfy the edge orientation invariant:
///
/// The sum of all edge orientations must be divisible by two.
///
/// This validator assumes the standard color scheme defined by [CubeColor]
/// and the coordinate system used by [CubePieceExtractor].
class CubeEdgeOrientationValidator {
  /// Creates an edge orientation validator.
  const CubeEdgeOrientationValidator({
    this.extractor = const CubePieceExtractor(),
  });

  /// The number of edges in a standard 3x3 cube.
  static const int expectedEdgeCount = 12;

  /// The number of possible orientations for each edge.
  static const int orientationCount = 2;

  /// Extracts cube pieces from the facelet representation.
  final CubePieceExtractor extractor;

  /// Validates the edge orientations of the provided [cube].
  ///
  /// Returns a valid result when all twelve edges are present and their
  /// orientation sum satisfies the mathematical invariant.
  CubeValidationResult validate(Cube cube) {
    final edges = extractor.extractEdges(cube);

    return validateEdges(edges);
  }

  /// Validates the orientations of the provided [edges].
  ///
  /// Returns an invalid result when:
  ///
  /// - The number of pieces is not twelve.
  /// - A piece is not a valid edge.
  /// - An edge orientation cannot be determined.
  /// - The sum of orientations is not divisible by two.
  CubeValidationResult validateEdges(Iterable<CubePiece> edges) {
    final pieces = edges.toList(growable: false);

    if (pieces.length != expectedEdgeCount) {
      return _invalidResult();
    }

    final sum = orientationSum(pieces);

    if (sum == null) {
      return _invalidResult();
    }

    if (sum % orientationCount != 0) {
      return _invalidResult();
    }

    return CubeValidationResult.valid();
  }

  /// Determines the orientation of an edge.
  ///
  /// Returns:
  ///
  /// - `0` when the reference color is on the first ordered face.
  /// - `1` when the reference color is on the second ordered face.
  /// - `null` when the orientation cannot be determined.
  ///
  /// Edge identities containing white or yellow use that color as their
  /// reference. Other edges use green or blue.
  int? orientationOf(CubePiece piece) {
    if (piece.type != CubePieceType.edge) {
      return null;
    }

    final orderedFaces = _orderedFaces(piece);

    if (orderedFaces == null) {
      return null;
    }

    final referenceColor = _referenceColor(piece);

    if (referenceColor == null) {
      return null;
    }

    if (piece.colorOn(orderedFaces.first) == referenceColor) {
      return 0;
    }

    if (piece.colorOn(orderedFaces.last) == referenceColor) {
      return 1;
    }

    return null;
  }

  /// Calculates the sum of the provided edge orientations.
  ///
  /// Returns `null` if any edge orientation cannot be determined.
  ///
  /// An empty collection produces a sum of zero. The required number
  /// of edges is checked separately by [validateEdges].
  int? orientationSum(Iterable<CubePiece> edges) {
    var sum = 0;

    for (final edge in edges) {
      final orientation = orientationOf(edge);

      if (orientation == null) {
        return null;
      }

      sum += orientation;
    }

    return sum;
  }

  /// Determines the reference color of an edge.
  ///
  /// White and yellow have priority for identities containing either color.
  /// Otherwise, green or blue is used as the reference.
  ///
  /// Opposite reference colors in the same edge are rejected.
  CubeColor? _referenceColor(CubePiece piece) {
    final verticalColors = piece.stickers.values
        .where((color) => color == CubeColor.white || color == CubeColor.yellow)
        .toList(growable: false);

    if (verticalColors.length == 1) {
      return verticalColors.single;
    }

    if (verticalColors.length > 1) {
      return null;
    }

    final depthColors = piece.stickers.values
        .where((color) => color == CubeColor.green || color == CubeColor.blue)
        .toList(growable: false);

    if (depthColors.length == 1) {
      return depthColors.single;
    }

    return null;
  }

  /// Returns the ordered faces associated with an edge position.
  ///
  /// The first face follows this priority:
  ///
  /// 1. Up or down, when the position has a vertical coordinate.
  /// 2. Front or back, for positions in the middle layer.
  ///
  /// This convention is applied consistently to all twelve positions.
  List<CubeFace>? _orderedFaces(CubePiece piece) {
    final position = piece.position;

    final x = position.x;
    final y = position.y;
    final z = position.z;

    if (x.abs() > 1 || y.abs() > 1 || z.abs() > 1) {
      return null;
    }

    if (x.abs() + y.abs() + z.abs() != 2) {
      return null;
    }

    if (piece.stickers.length != 2) {
      return null;
    }

    final CubeFace? verticalFace = switch (y) {
      1 => CubeFace.up,
      -1 => CubeFace.down,
      _ => null,
    };

    final CubeFace? depthFace = switch (z) {
      1 => CubeFace.front,
      -1 => CubeFace.back,
      _ => null,
    };

    final CubeFace? horizontalFace = switch (x) {
      1 => CubeFace.right,
      -1 => CubeFace.left,
      _ => null,
    };

    final List<CubeFace> faces;

    if (verticalFace != null) {
      final secondaryFace = depthFace ?? horizontalFace;

      if (secondaryFace == null) {
        return null;
      }

      faces = [verticalFace, secondaryFace];
    } else {
      if (depthFace == null || horizontalFace == null) {
        return null;
      }

      faces = [depthFace, horizontalFace];
    }

    if (!piece.stickers.containsKey(faces.first) ||
        !piece.stickers.containsKey(faces.last)) {
      return null;
    }

    return faces;
  }

  /// Creates the standard invalid edge orientation result.
  CubeValidationResult _invalidResult() {
    return CubeValidationResult.invalid({
      CubeValidationError.invalidEdgeOrientation,
    });
  }
}
