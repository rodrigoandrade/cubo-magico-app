/// Represents the possible validation errors of a Rubik's Cube state.
///
/// These errors can be used by the manual editor, camera scanner,
/// solver, and user interface.
enum CubeValidationError {
  /// The cube does not contain exactly 54 facelets.
  invalidFaceletCount,

  /// One or more colors do not appear exactly nine times.
  invalidColorCount,

  /// One or more center facelets do not match their expected colors.
  invalidCenter,

  /// One or more corner pieces are invalid.
  invalidCorner,

  /// One or more edge pieces are invalid.
  invalidEdge,

  /// A corner piece appears more than once.
  duplicatedCorner,

  /// An expected corner piece is missing.
  missingCorner,

  /// An edge piece appears more than once.
  duplicatedEdge,

  /// An expected edge piece is missing.
  missingEdge,

  /// The corner orientation is physically impossible.
  invalidCornerOrientation,
  invalidCornerChirality,

  /// The edge orientation is physically impossible.
  invalidEdgeOrientation,

  /// The corner and edge permutation parities are incompatible.
  invalidPermutationParity,
}
