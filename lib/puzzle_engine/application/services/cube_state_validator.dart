import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_face.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_result.dart';

/// Validates the structural consistency of a standard 3x3 Rubik's Cube.
///
/// The validator checks the number of facelets, the distribution of
/// colors, and the expected position of center facelets.
///
/// Physical solvability checks will be added in a later stage.
class CubeStateValidator {
  /// Creates a cube state validator.
  const CubeStateValidator();

  /// The expected number of facelets for each color.
  static const int expectedColorCount = 9;

  /// The index of the center facelet within a face.
  static const int centerIndex = 4;

  /// Validates the provided cube state.
  ///
  /// Returns a validation result containing all detected errors.
  CubeValidationResult validate(Cube cube) {
    return validateFacelets(cube.facelets);
  }

  /// Validates a raw list of facelet colors.
  ///
  /// The expected face order is U, D, L, R, F, B.
  ///
  /// This method can be used before creating a [Cube] entity.
  CubeValidationResult validateFacelets(List<CubeColor> facelets) {
    final errors = <CubeValidationError>{};

    if (!_hasValidFaceletCount(facelets)) {
      errors.add(CubeValidationError.invalidFaceletCount);

      // Other checks require a complete cube state.
      return CubeValidationResult.invalid(errors);
    }

    if (!_hasValidColorCount(facelets)) {
      errors.add(CubeValidationError.invalidColorCount);
    }

    if (!_hasValidCenters(facelets)) {
      errors.add(CubeValidationError.invalidCenter);
    }

    return CubeValidationResult(errors);
  }

  /// Returns true when the cube contains exactly 54 facelets.
  bool _hasValidFaceletCount(List<CubeColor> facelets) {
    return facelets.length == Cube.totalFacelets;
  }

  /// Returns true when every cube color appears exactly nine times.
  bool _hasValidColorCount(List<CubeColor> facelets) {
    final counts = <CubeColor, int>{
      for (final color in CubeColor.values) color: 0,
    };

    for (final color in facelets) {
      counts[color] = counts[color]! + 1;
    }

    for (final color in CubeColor.values) {
      if (counts[color] != expectedColorCount) {
        return false;
      }
    }

    return true;
  }

  /// Returns true when every center matches its expected face color.
  bool _hasValidCenters(List<CubeColor> facelets) {
    for (final face in CubeFace.values) {
      final index = face.index * 9 + centerIndex;

      if (facelets[index] != face.centerColor) {
        return false;
      }
    }

    return true;
  }
}
