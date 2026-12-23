import 'vector3.dart';

/// Provides discrete 90-degree rotations around the three coordinate axes.
class CubeRotation {
  CubeRotation._();

  /// Rotates a vector around the X axis.
  ///
  /// Positive quarter turns follow the right-hand rule.
  static Vector3 rotateX(Vector3 vector, int quarterTurns) {
    final turns = _normalize(quarterTurns);

    switch (turns) {
      case 0:
        return vector;
      case 1:
        return Vector3(vector.x, -vector.z, vector.y);
      case 2:
        return Vector3(vector.x, -vector.y, -vector.z);
      case 3:
        return Vector3(vector.x, vector.z, -vector.y);
      default:
        throw StateError('Unexpected rotation value.');
    }
  }

  /// Rotates a vector around the Y axis.
  static Vector3 rotateY(Vector3 vector, int quarterTurns) {
    final turns = _normalize(quarterTurns);

    switch (turns) {
      case 0:
        return vector;
      case 1:
        return Vector3(vector.z, vector.y, -vector.x);
      case 2:
        return Vector3(-vector.x, vector.y, -vector.z);
      case 3:
        return Vector3(-vector.z, vector.y, vector.x);
      default:
        throw StateError('Unexpected rotation value.');
    }
  }

  /// Rotates a vector around the Z axis.
  static Vector3 rotateZ(Vector3 vector, int quarterTurns) {
    final turns = _normalize(quarterTurns);

    switch (turns) {
      case 0:
        return vector;
      case 1:
        return Vector3(-vector.y, vector.x, vector.z);
      case 2:
        return Vector3(-vector.x, -vector.y, vector.z);
      case 3:
        return Vector3(vector.y, -vector.x, vector.z);
      default:
        throw StateError('Unexpected rotation value.');
    }
  }

  static int _normalize(int quarterTurns) {
    return quarterTurns % 4;
  }
}
