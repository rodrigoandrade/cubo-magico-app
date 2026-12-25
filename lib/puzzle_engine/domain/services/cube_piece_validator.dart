import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_result.dart';

/// Validates the identity and uniqueness of Rubik's Cube pieces.
///
/// The validator checks whether all extracted corner and edge pieces
/// belong to the standard 3x3 cube color scheme.
///
/// It detects invalid, duplicated, and missing pieces.
///
/// Piece orientation and permutation parity are handled by separate
/// validators.
class CubePieceValidator {
  /// Creates a cube piece validator.
  const CubePieceValidator({this.extractor = const CubePieceExtractor()});

  final CubePieceExtractor extractor;

  /// Expected number of corner pieces.
  static const int expectedCornerCount = 8;

  /// Expected number of edge pieces.
  static const int expectedEdgeCount = 12;

  /// Validates the pieces extracted from [cube].
  CubeValidationResult validate(Cube cube) {
    final pieces = extractor.extractAll(cube);
    return validatePieces(pieces);
  }

  /// Validates an iterable of already extracted [pieces].
  ///
  /// This method is also useful for isolated unit tests.
  CubeValidationResult validatePieces(Iterable<CubePiece> pieces) {
    final errors = <CubeValidationError>{};
    final actualPieces = List<CubePiece>.of(pieces);

    final expectedPieces = extractor.extractAll(Cube.solved());

    final expectedCorners = _signaturesOf(expectedPieces, CubePieceType.corner);

    final expectedEdges = _signaturesOf(expectedPieces, CubePieceType.edge);

    final actualCorners = _signaturesOf(actualPieces, CubePieceType.corner);

    final actualEdges = _signaturesOf(actualPieces, CubePieceType.edge);

    _validateType(
      expected: expectedCorners,
      actual: actualCorners,
      expectedCount: expectedCornerCount,
      invalidError: CubeValidationError.invalidCorner,
      duplicatedError: CubeValidationError.duplicatedCorner,
      missingError: CubeValidationError.missingCorner,
      errors: errors,
    );

    _validateType(
      expected: expectedEdges,
      actual: actualEdges,
      expectedCount: expectedEdgeCount,
      invalidError: CubeValidationError.invalidEdge,
      duplicatedError: CubeValidationError.duplicatedEdge,
      missingError: CubeValidationError.missingEdge,
      errors: errors,
    );

    return CubeValidationResult(errors);
  }

  /// Builds the color signatures for the requested piece type.
  Map<String, int> _signaturesOf(
    Iterable<CubePiece> pieces,
    CubePieceType type,
  ) {
    final signatures = <String, int>{};

    for (final piece in pieces.where((piece) => piece.type == type)) {
      final signature = _signature(piece);

      signatures.update(signature, (count) => count + 1, ifAbsent: () => 1);
    }

    return signatures;
  }

  /// Creates a canonical signature independent of sticker ordering.
  ///
  /// The color indexes are sorted so that the same physical piece
  /// has the same signature regardless of its orientation.
  String _signature(CubePiece piece) {
    final colorIndexes = piece.colors.map((color) => color.index).toList()
      ..sort();

    return colorIndexes.join('-');
  }

  /// Compares actual piece signatures with the expected inventory.
  void _validateType({
    required Map<String, int> expected,
    required Map<String, int> actual,
    required int expectedCount,
    required CubeValidationError invalidError,
    required CubeValidationError duplicatedError,
    required CubeValidationError missingError,
    required Set<CubeValidationError> errors,
  }) {
    final actualCount = actual.values.fold<int>(
      0,
      (total, count) => total + count,
    );

    if (actualCount != expectedCount) {
      errors.add(invalidError);
    }

    for (final entry in actual.entries) {
      if (!expected.containsKey(entry.key)) {
        errors.add(invalidError);
      }

      if (entry.value > 1) {
        errors.add(duplicatedError);
      }
    }

    for (final signature in expected.keys) {
      if ((actual[signature] ?? 0) == 0) {
        errors.add(missingError);
      }
    }
  }
}
