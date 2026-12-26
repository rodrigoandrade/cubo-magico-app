import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_result.dart';

/// Validates the spatial handedness of Rubik's Cube corners.
///
/// A physically valid corner can only undergo cyclic permutations
/// of its stickers. Reflected sticker arrangements cannot be
/// produced by legal cube rotations.
class CubeCornerChiralityValidator {
  /// Creates a corner chirality validator.
  const CubeCornerChiralityValidator({
    this.extractor = const CubePieceExtractor(),
  });

  /// Expected number of corners in a standard 3x3x3 cube.
  static const int expectedCornerCount = 8;

  /// Extracts corners from a cube.
  final CubePieceExtractor extractor;

  /// Validates the chirality of all corners in a cube.
  CubeValidationResult validate(Cube cube) {
    final corners = extractor.extractCorners(cube);

    return validateCorners(corners);
  }

  /// Validates the chirality of a collection of corners.
  CubeValidationResult validateCorners(Iterable<CubePiece> corners) {
    final pieces = corners.toList(growable: false);

    if (pieces.length != expectedCornerCount) {
      return _invalidResult();
    }

    for (final piece in pieces) {
      if (!hasValidChirality(piece)) {
        return _invalidResult();
      }
    }

    return CubeValidationResult.valid();
  }

  /// Determines whether a corner preserves its physical
  /// sticker handedness.
  ///
  /// Returns false when the piece is malformed, unknown,
  /// or contains a reflected sticker arrangement.
  bool hasValidChirality(CubePiece piece) {
    if (piece.type != CubePieceType.corner) {
      return false;
    }

    final currentColors = _orderedColors(piece);

    if (currentColors == null) {
      return false;
    }

    final referencePiece = _findReferencePiece(piece);

    if (referencePiece == null) {
      return false;
    }

    final referenceColors = _orderedColors(referencePiece);

    if (referenceColors == null) {
      return false;
    }

    return _isCyclicPermutation(referenceColors, currentColors);
  }

  /// Finds the solved reference corner with the same colors.
  CubePiece? _findReferencePiece(CubePiece piece) {
    final currentSignature = _signature(piece);

    final solvedCorners = extractor.extractCorners(Cube.solved());

    for (final referencePiece in solvedCorners) {
      if (_signature(referencePiece) == currentSignature) {
        return referencePiece;
      }
    }

    return null;
  }

  /// Returns the colors of a corner using a consistently
  /// handed spatial face ordering.
  List<CubeColor>? _orderedColors(CubePiece piece) {
    final orderedFaces = _orderedFaces(piece);

    if (orderedFaces == null) {
      return null;
    }

    final colors = <CubeColor>[];

    for (final face in orderedFaces) {
      final color = piece.colorOn(face);

      if (color == null) {
        return null;
      }

      colors.add(color);
    }

    return colors;
  }

  /// Returns the faces of a corner in a consistently
  /// handed coordinate ordering.
  ///
  /// The coordinate system uses:
  /// X: left and right.
  /// Y: down and up.
  /// Z: back and front.
  List<CubeFace>? _orderedFaces(CubePiece piece) {
    final position = piece.position;

    final x = position.x;
    final y = position.y;
    final z = position.z;

    if (x.abs() != 1 || y.abs() != 1 || z.abs() != 1) {
      return null;
    }

    if (piece.stickers.length != 3) {
      return null;
    }

    final verticalFace = y > 0 ? CubeFace.up : CubeFace.down;

    final horizontalFace = x > 0 ? CubeFace.right : CubeFace.left;

    final depthFace = z > 0 ? CubeFace.front : CubeFace.back;

    final List<CubeFace> faces;

    if (x * y * z > 0) {
      faces = [verticalFace, horizontalFace, depthFace];
    } else {
      faces = [verticalFace, depthFace, horizontalFace];
    }

    if (faces.any((face) => !piece.stickers.containsKey(face))) {
      return null;
    }

    return faces;
  }

  /// Creates an orientation-independent piece signature.
  String _signature(CubePiece piece) {
    final colorIndexes =
        piece.stickers.values
            .map((color) => color.index)
            .toList(growable: false)
          ..sort();

    return colorIndexes.join('-');
  }

  /// Checks whether two color sequences differ only by
  /// a cyclic rotation.
  ///
  /// ABC, BCA and CAB are equivalent.
  ///
  /// ACB, CBA and BAC are reflected arrangements.
  bool _isCyclicPermutation(
    List<CubeColor> reference,
    List<CubeColor> current,
  ) {
    if (reference.length != 3 || current.length != 3) {
      return false;
    }

    for (var shift = 0; shift < 3; shift++) {
      var matches = true;

      for (var index = 0; index < 3; index++) {
        final referenceIndex = (index + shift) % 3;

        if (current[index] != reference[referenceIndex]) {
          matches = false;
          break;
        }
      }

      if (matches) {
        return true;
      }
    }

    return false;
  }

  /// Creates an invalid chirality validation result.
  CubeValidationResult _invalidResult() {
    return CubeValidationResult.invalid({
      CubeValidationError.invalidCornerChirality,
    });
  }
}
