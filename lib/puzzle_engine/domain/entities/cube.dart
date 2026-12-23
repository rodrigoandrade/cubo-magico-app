import '../value_objects/cube_color.dart';
import '../value_objects/cube_face.dart';

/// Represents the state of a standard 3x3 Rubik's Cube.
///
/// The cube is represented by 54 facelets:
/// six faces containing nine facelets each.
///
/// Face order:
/// U, D, L, R, F, B.
class Cube {
  static const int faceSize = 3;
  static const int faceCount = 6;
  static const int totalFacelets = faceSize * faceSize * faceCount;

  final List<CubeColor> _facelets;

  /// Creates a cube from exactly 54 facelet colors.
  ///
  /// The provided list is copied to prevent external modifications.
  Cube(List<CubeColor> facelets)
    : assert(facelets.length == totalFacelets),
      _facelets = List.unmodifiable(facelets);

  /// Creates a solved 3x3 Rubik's Cube.
  factory Cube.solved() {
    final facelets = <CubeColor>[];

    for (final face in CubeFace.values) {
      facelets.addAll(List<CubeColor>.filled(9, face.centerColor));
    }

    return Cube(facelets);
  }

  /// Returns the color at the specified face, row and column.
  CubeColor colorAt(CubeFace face, int row, int column) {
    if (row < 0 || row >= faceSize) {
      throw RangeError.range(row, 0, faceSize - 1, 'row');
    }

    if (column < 0 || column >= faceSize) {
      throw RangeError.range(column, 0, faceSize - 1, 'column');
    }

    final index = face.index * 9 + row * faceSize + column;

    return _facelets[index];
  }

  /// Returns an immutable copy of all facelets.
  List<CubeColor> get facelets => _facelets;

  /// Returns true when all facelets match their face center color.
  bool get isSolved {
    for (final face in CubeFace.values) {
      for (var row = 0; row < faceSize; row++) {
        for (var column = 0; column < faceSize; column++) {
          if (colorAt(face, row, column) != face.centerColor) {
            return false;
          }
        }
      }
    }

    return true;
  }

  /// Creates an independent cube with the same state.
  Cube copy() => Cube(_facelets);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Cube) return false;

    for (var i = 0; i < totalFacelets; i++) {
      if (_facelets[i] != other._facelets[i]) {
        return false;
      }
    }

    return true;
  }

  @override
  int get hashCode => Object.hashAll(_facelets);
}
