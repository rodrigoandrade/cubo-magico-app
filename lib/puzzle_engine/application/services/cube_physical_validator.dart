import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';
import 'package:cubo_magico/puzzle_engine/application/services/cube_state_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_corner_orientation_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_edge_orientation_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_permutation_parity_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_validator.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_result.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_corner_chirality_validator.dart';

/// Validates whether a Rubik's Cube configuration is physically reachable.
///
/// This service coordinates the basic state validation and the mathematical
/// rules required by a standard 3x3 Rubik's Cube.
///
/// A physically valid cube must satisfy the following requirements:
///
/// * Every color must appear exactly nine times.
/// * Every center must match its corresponding face.
/// * Every corner and edge must have a valid and unique identity.
/// * The sum of corner orientations must be divisible by three.
/// * The sum of edge orientations must be divisible by two.
/// * Corner and edge permutation parities must be equal.
///
/// The validator does not modify the provided cube.
class CubePhysicalValidator {
  /// Creates a physical cube validator.
  ///
  /// Dependencies can be provided explicitly for testing or customization.
  const CubePhysicalValidator({
    this.stateValidator = const CubeStateValidator(),
    this.pieceExtractor = const CubePieceExtractor(),
    this.pieceValidator = const CubePieceValidator(),
    this.cornerOrientationValidator = const CubeCornerOrientationValidator(),
    this.edgeOrientationValidator = const CubeEdgeOrientationValidator(),
    this.permutationParityValidator = const CubePermutationParityValidator(),
    this.cornerChiralityValidator = const CubeCornerChiralityValidator(),
  });

  /// Validates the basic cube state.
  final CubeStateValidator stateValidator;

  /// Extracts the physical pieces from the cube facelets.
  final CubePieceExtractor pieceExtractor;

  /// Validates the identity and uniqueness of physical pieces.
  final CubePieceValidator pieceValidator;

  /// Validates the orientation invariant of corner pieces.
  final CubeCornerOrientationValidator cornerOrientationValidator;

  /// Validates the orientation invariant of edge pieces.
  final CubeEdgeOrientationValidator edgeOrientationValidator;

  /// Validates the permutation parity of corners and edges.
  final CubePermutationParityValidator permutationParityValidator;

  final CubeCornerChiralityValidator cornerChiralityValidator;

  /// Expected number of corner pieces in a standard 3x3 cube.
  static const int expectedCornerCount = 8;

  /// Expected number of edge pieces in a standard 3x3 cube.
  static const int expectedEdgeCount = 12;

  /// Expected number of movable pieces in a standard 3x3 cube.
  static const int expectedPieceCount = expectedCornerCount + expectedEdgeCount;

  /// Validates whether the provided cube is physically reachable.
  ///
  /// Basic state validation is performed before extracting physical pieces.
  ///
  /// If the basic state is invalid, its errors are returned immediately.
  ///
  /// Otherwise, all physical validation errors are collected and returned.
  CubeValidationResult validate(Cube cube) {
    final stateResult = stateValidator.validate(cube);

    if (!stateResult.isValid) {
      return stateResult;
    }

    final corners = pieceExtractor.extractCorners(cube);
    final edges = pieceExtractor.extractEdges(cube);

    final errors = <CubeValidationError>{};

    final pieceResult = pieceValidator.validatePieces([...corners, ...edges]);

    errors.addAll(pieceResult.errors);

    final cornerOrientationResult = cornerOrientationValidator.validateCorners(
      corners,
    );

    errors.addAll(cornerOrientationResult.errors);

    final edgeOrientationResult = edgeOrientationValidator.validateEdges(edges);

    errors.addAll(edgeOrientationResult.errors);

    final parityResult = permutationParityValidator.validatePieces([
      ...corners,
      ...edges,
    ]);

    errors.addAll(parityResult.errors);

    final cornerChiralityResult = cornerChiralityValidator.validateCorners(
      corners,
    );

    errors.addAll(cornerChiralityResult.errors);

    return _buildResult(errors);
  }

  /// Validates a collection of raw cube facelets.
  ///
  /// This method should be used when the facelets have not yet been
  /// converted into a [Cube], such as during camera scanning or manual
  /// color editing.
  ///
  /// Basic facelet validation is performed before constructing the cube.
  CubeValidationResult validateFacelets(List<CubeColor> facelets) {
    final stateResult = stateValidator.validateFacelets(facelets);

    if (!stateResult.isValid) {
      return stateResult;
    }

    final cube = Cube(facelets);

    return validate(cube);
  }

  /// Returns a valid result when no errors are present.
  ///
  /// Otherwise, returns an invalid result containing all detected errors.
  CubeValidationResult _buildResult(Set<CubeValidationError> errors) {
    if (errors.isEmpty) {
      return CubeValidationResult.valid();
    }

    return CubeValidationResult.invalid(errors);
  }
}
