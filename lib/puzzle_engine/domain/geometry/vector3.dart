/// Represents an immutable vector in three-dimensional space.
///
/// Coordinates use integer values because Rubik's Cube geometry
/// operates on discrete positions and directions.
class Vector3 {
  const Vector3(this.x, this.y, this.z);

  final int x;
  final int y;
  final int z;

  /// Returns the sum of two vectors.
  Vector3 operator +(Vector3 other) {
    return Vector3(x + other.x, y + other.y, z + other.z);
  }

  /// Returns the difference between two vectors.
  Vector3 operator -(Vector3 other) {
    return Vector3(x - other.x, y - other.y, z - other.z);
  }

  /// Returns the dot product of two vectors.
  int dot(Vector3 other) {
    return x * other.x + y * other.y + z * other.z;
  }

  /// Returns the cross product of two vectors.
  Vector3 cross(Vector3 other) {
    return Vector3(
      y * other.z - z * other.y,
      z * other.x - x * other.z,
      x * other.y - y * other.x,
    );
  }

  /// Returns the vector with all coordinates multiplied by -1.
  Vector3 operator -() => Vector3(-x, -y, -z);

  @override
  bool operator ==(Object other) {
    return other is Vector3 && other.x == x && other.y == y && other.z == z;
  }

  @override
  int get hashCode => Object.hash(x, y, z);

  @override
  String toString() => 'Vector3($x, $y, $z)';
}
