import '../value_objects/cube_face.dart';
import 'facelet_position.dart';
import 'vector3.dart';

/// Provides the geometric mapping of a standard 3x3 Rubik's Cube.
///
/// Each facelet is represented by a 3D position and an outward normal.
class CubeGeometry {
  CubeGeometry._();

  static const int size = 3;

  /// Converts a face, row and column into a 3D facelet position.
  ///
  /// Rows and columns range from 0 to 2.
  static FaceletPosition faceletAt(CubeFace face, int row, int column) {
    if (row < 0 || row >= size) {
      throw RangeError.range(row, 0, size - 1, 'row');
    }

    if (column < 0 || column >= size) {
      throw RangeError.range(column, 0, size - 1, 'column');
    }

    final horizontal = column - 1;
    final vertical = 1 - row;

    switch (face) {
      case CubeFace.front:
        return FaceletPosition(
          position: Vector3(horizontal, vertical, 1),
          normal: const Vector3(0, 0, 1),
        );

      case CubeFace.back:
        return FaceletPosition(
          position: Vector3(-horizontal, vertical, -1),
          normal: const Vector3(0, 0, -1),
        );

      case CubeFace.up:
        return FaceletPosition(
          position: Vector3(horizontal, 1, row - 1),
          normal: const Vector3(0, 1, 0),
        );

      case CubeFace.down:
        return FaceletPosition(
          position: Vector3(horizontal, -1, 1 - row),
          normal: const Vector3(0, -1, 0),
        );

      case CubeFace.right:
        return FaceletPosition(
          position: Vector3(1, vertical, 1 - column),
          normal: const Vector3(1, 0, 0),
        );

      case CubeFace.left:
        return FaceletPosition(
          position: Vector3(-1, vertical, column - 1),
          normal: const Vector3(-1, 0, 0),
        );
    }
  }

  /// Returns all 54 facelet positions in face, row and column order.
  static List<FaceletPosition> get allFacelets {
    return List.unmodifiable([
      for (final face in CubeFace.values)
        for (var row = 0; row < size; row++)
          for (var column = 0; column < size; column++)
            faceletAt(face, row, column),
    ]);
  }
}
