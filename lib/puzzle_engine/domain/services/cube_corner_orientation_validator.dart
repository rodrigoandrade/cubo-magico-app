import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_result.dart';

/// Validates the orientation of the eight corners of a 3x3 Rubik's Cube.
///
/// A physically reachable cube must satisfy the corner twist invariant:
/// the sum of all corner orientations must be divisible by three.
///
/// This validator assumes the standard fixed-center color scheme.
/// Piece identity, edge orientation and permutation parity must be
/// validated separately.
class CubeCornerOrientationValidator {
  /// Creates a corner orientation validator.
  const CubeCornerOrientationValidator({
    this.extractor = const CubePieceExtractor(),
  });

  final CubePieceExtractor extractor;

  /// Expected number of corners in a standard 3x3 cube.
  static const int expectedCornerCount = 8;

  /// Number of possible orientations for each corner.
  static const int orientationCount = 3;

  /// Validates the orientation of the corners extracted from [cube].
  CubeValidationResult validate(Cube cube) {
    return validateCorners(extractor.extractCorners(cube));
  }

  /// Validates the orientation of a collection of corner pieces.
  ///
  /// Returns an invalid result when the collection does not contain
  /// exactly eight corners or when the orientation cannot be determined.
  CubeValidationResult validateCorners(Iterable<CubePiece> corners) {
    final pieces = corners.toList(growable: false);

    if (pieces.length != expectedCornerCount) {
      return CubeValidationResult.invalid({
        CubeValidationError.invalidCornerOrientation,
      });
    }

    var orientationSum = 0;

    for (final piece in pieces) {
      final orientation = orientationOf(piece);

      if (orientation == null) {
        return CubeValidationResult.invalid({
          CubeValidationError.invalidCornerOrientation,
        });
      }

      orientationSum += orientation;
    }

    if (orientationSum % orientationCount != 0) {
      return CubeValidationResult.invalid({
        CubeValidationError.invalidCornerOrientation,
      });
    }

    return CubeValidationResult.valid();
  }

  /// Calculates the orientation of a single corner.
  ///
  /// Returns:
  /// - `0` when the reference color occupies the first ordered face.
  /// - `1` when it occupies the second ordered face.
  /// - `2` when it occupies the third ordered face.
  /// - `null` when the corner is malformed or its orientation cannot
  ///   be determined.
  ///
  /// The reference color is white or yellow, corresponding to the
  /// up and down centers of the standard color scheme.
  int? orientationOf(CubePiece piece) {
    if (piece.type != CubePieceType.corner) {
      return null;
    }

    final orderedFaces = _orderedFaces(piece);

    if (orderedFaces == null) {
      return null;
    }

    final referenceColors = piece.stickers.values.where(
      (color) => color == CubeColor.white || color == CubeColor.yellow,
    );

    if (referenceColors.length != 1) {
      return null;
    }

    final referenceColor = referenceColors.single;

    for (var index = 0; index < orderedFaces.length; index++) {
      if (piece.colorOn(orderedFaces[index]) == referenceColor) {
        return index;
      }
    }

    return null;
  }

  /// Returns the sum of all corner orientations.
  ///
  /// Returns `null` if any piece has an undefined orientation.
  int? orientationSum(Iterable<CubePiece> corners) {
    var sum = 0;

    for (final corner in corners) {
      final orientation = orientationOf(corner);

      if (orientation == null) {
        return null;
      }

      sum += orientation;
    }

    return sum;
  }

  /// Determines the ordered faces of a corner from its position.
  ///
  /// The first face is always up or down.
  /// The remaining faces are ordered consistently according to
  /// the handedness of the corner position.
  List<CubeFace>? _orderedFaces(CubePiece piece) {
    final position = piece.position;

    if (position.x.abs() != 1 ||
        position.y.abs() != 1 ||
        position.z.abs() != 1) {
      return null;
    }

    final verticalFace = position.y > 0 ? CubeFace.up : CubeFace.down;

    final horizontalFace = position.x > 0 ? CubeFace.right : CubeFace.left;

    final depthFace = position.z > 0 ? CubeFace.front : CubeFace.back;

    final orderedFaces = position.x * position.y * position.z > 0
        ? [verticalFace, horizontalFace, depthFace]
        : [verticalFace, depthFace, horizontalFace];

    if (orderedFaces.any((face) => !piece.stickers.containsKey(face))) {
      return null;
    }

    return orderedFaces;
  }
}
