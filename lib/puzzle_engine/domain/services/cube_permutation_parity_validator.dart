import 'package:cubo_magico/puzzle_engine/domain/entities/cube.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece.dart';
import 'package:cubo_magico/puzzle_engine/domain/services/cube_piece_extractor.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';
import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_result.dart';

/// Validates the permutation parity of a standard 3x3 Rubik's Cube.
///
/// A physically reachable cube must have matching permutation parity
/// between its corner and edge pieces.
///
/// This validator does not validate piece orientation.
class CubePermutationParityValidator {
  /// Creates a permutation parity validator.
  const CubePermutationParityValidator({
    this.extractor = const CubePieceExtractor(),
  });

  /// The expected number of corner pieces.
  static const int expectedCornerCount = 8;

  /// The expected number of edge pieces.
  static const int expectedEdgeCount = 12;

  /// The expected total number of movable pieces.
  static const int expectedPieceCount = expectedCornerCount + expectedEdgeCount;

  /// The extractor used to obtain movable cube pieces.
  final CubePieceExtractor extractor;

  /// Validates the permutation parity of a cube.
  ///
  /// Returns a valid result when the corner and edge permutations
  /// have the same parity.
  CubeValidationResult validate(Cube cube) {
    final pieces = extractor.extractAll(cube);

    return validatePieces(pieces);
  }

  /// Validates the permutation parity of extracted cube pieces.
  ///
  /// Returns an invalid result when the piece collection is incomplete,
  /// contains invalid identities or positions, or has mismatched parity.
  CubeValidationResult validatePieces(Iterable<CubePiece> pieces) {
    final allPieces = pieces.toList(growable: false);

    if (allPieces.length != expectedPieceCount) {
      return _invalidResult();
    }

    final corners = allPieces
        .where((piece) => piece.type == CubePieceType.corner)
        .toList(growable: false);

    final edges = allPieces
        .where((piece) => piece.type == CubePieceType.edge)
        .toList(growable: false);

    final cornersParity = cornerParity(corners);
    final edgesParity = edgeParity(edges);

    if (cornersParity == null || edgesParity == null) {
      return _invalidResult();
    }

    if (cornersParity != edgesParity) {
      return _invalidResult();
    }

    return CubeValidationResult.valid();
  }

  /// Returns the permutation parity of the corner pieces.
  ///
  /// Returns zero for an even permutation, one for an odd permutation,
  /// or null when the permutation cannot be determined.
  int? cornerParity(Iterable<CubePiece> corners) {
    return _permutationParity(
      pieces: corners,
      type: CubePieceType.corner,
      expectedCount: expectedCornerCount,
    );
  }

  /// Returns the permutation parity of the edge pieces.
  ///
  /// Returns zero for an even permutation, one for an odd permutation,
  /// or null when the permutation cannot be determined.
  int? edgeParity(Iterable<CubePiece> edges) {
    return _permutationParity(
      pieces: edges,
      type: CubePieceType.edge,
      expectedCount: expectedEdgeCount,
    );
  }

  /// Calculates the parity of a piece permutation.
  ///
  /// The solved cube provides the reference piece identities and positions.
  /// Both reference and current pieces are ordered by their coordinates.
  int? _permutationParity({
    required Iterable<CubePiece> pieces,
    required CubePieceType type,
    required int expectedCount,
  }) {
    final currentPieces = pieces.toList(growable: false);

    if (currentPieces.length != expectedCount) {
      return null;
    }

    if (currentPieces.any((piece) => piece.type != type)) {
      return null;
    }

    final solvedCube = Cube.solved();

    final List<CubePiece> referencePieces;

    switch (type) {
      case CubePieceType.corner:
        referencePieces = extractor
            .extractCorners(solvedCube)
            .toList(growable: false);

      case CubePieceType.edge:
        referencePieces = extractor
            .extractEdges(solvedCube)
            .toList(growable: false);
    }

    if (referencePieces.length != expectedCount) {
      return null;
    }

    referencePieces.sort(_comparePositions);
    currentPieces.sort(_comparePositions);

    final referenceIndexes = <String, int>{};

    for (var index = 0; index < referencePieces.length; index++) {
      final signature = _pieceSignature(referencePieces[index]);

      if (referenceIndexes.containsKey(signature)) {
        return null;
      }

      referenceIndexes[signature] = index;
    }

    final permutation = <int>[];
    final usedIndexes = <int>{};

    for (var index = 0; index < currentPieces.length; index++) {
      final currentPiece = currentPieces[index];
      final referencePiece = referencePieces[index];

      if (currentPiece.position != referencePiece.position) {
        return null;
      }

      final signature = _pieceSignature(currentPiece);
      final referenceIndex = referenceIndexes[signature];

      if (referenceIndex == null) {
        return null;
      }

      if (!usedIndexes.add(referenceIndex)) {
        return null;
      }

      permutation.add(referenceIndex);
    }

    return _countInversions(permutation) % 2;
  }

  /// Compares two pieces by their three-dimensional positions.
  ///
  /// Coordinates are compared in X, Y and Z order.
  int _comparePositions(CubePiece first, CubePiece second) {
    final firstPosition = first.position;
    final secondPosition = second.position;

    final xComparison = firstPosition.x.compareTo(secondPosition.x);

    if (xComparison != 0) {
      return xComparison;
    }

    final yComparison = firstPosition.y.compareTo(secondPosition.y);

    if (yComparison != 0) {
      return yComparison;
    }

    return firstPosition.z.compareTo(secondPosition.z);
  }

  /// Creates an orientation-independent identity for a cube piece.
  ///
  /// Sticker colors are sorted by their enum indexes so that rotating
  /// a piece does not change its identity.
  String _pieceSignature(CubePiece piece) {
    final colorIndexes =
        piece.stickers.values
            .map((color) => color.index)
            .toList(growable: false)
          ..sort();

    return colorIndexes.join('-');
  }

  /// Counts the inversions in a permutation.
  ///
  /// An inversion occurs when a larger index appears before a smaller
  /// index in the permutation.
  int _countInversions(List<int> permutation) {
    var inversions = 0;

    for (var first = 0; first < permutation.length; first++) {
      for (var second = first + 1; second < permutation.length; second++) {
        if (permutation[first] > permutation[second]) {
          inversions++;
        }
      }
    }

    return inversions;
  }

  /// Creates an invalid permutation parity result.
  CubeValidationResult _invalidResult() {
    return CubeValidationResult.invalid({
      CubeValidationError.invalidPermutationParity,
    });
  }
}
