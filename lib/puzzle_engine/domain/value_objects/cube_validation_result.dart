import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_validation_error.dart';

/// Represents the result of a Rubik's Cube state validation.
///
/// The result contains an immutable collection of validation errors.
class CubeValidationResult {
  /// Creates a validation result from the provided errors.
  ///
  /// The errors are copied to prevent external modifications.
  CubeValidationResult(Iterable<CubeValidationError> errors)
    : errors = Set.unmodifiable(errors);

  /// Creates a valid validation result.
  factory CubeValidationResult.valid() {
    return CubeValidationResult(const []);
  }

  /// Creates an invalid validation result.
  ///
  /// At least one validation error must be provided.
  factory CubeValidationResult.invalid(Iterable<CubeValidationError> errors) {
    final result = CubeValidationResult(errors);

    if (result.errors.isEmpty) {
      throw ArgumentError(
        'An invalid validation result must contain at least one error.',
      );
    }

    return result;
  }

  /// The immutable collection of validation errors.
  final Set<CubeValidationError> errors;

  /// Returns true when no validation errors were found.
  bool get isValid => errors.isEmpty;

  /// Returns true when at least one validation error was found.
  bool get isInvalid => !isValid;

  /// Returns true when the result contains the specified error.
  bool hasError(CubeValidationError error) {
    return errors.contains(error);
  }

  /// Returns the number of distinct validation errors.
  int get errorCount => errors.length;

  @override
  String toString() {
    if (isValid) {
      return 'CubeValidationResult.valid';
    }

    return 'CubeValidationResult.invalid(${errors.join(', ')})';
  }
}
