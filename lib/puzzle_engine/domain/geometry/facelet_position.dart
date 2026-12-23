import 'vector3.dart';

/// Represents the 3D position and orientation of a cube facelet.
class FaceletPosition {
  const FaceletPosition({required this.position, required this.normal});

  /// Position of the facelet in 3D space.
  final Vector3 position;

  /// Direction of the facelet's outward-facing normal.
  final Vector3 normal;

  @override
  bool operator ==(Object other) {
    return other is FaceletPosition &&
        other.position == position &&
        other.normal == normal;
  }

  @override
  int get hashCode => Object.hash(position, normal);

  @override
  String toString() {
    return 'FaceletPosition(position: $position, normal: $normal)';
  }
}
