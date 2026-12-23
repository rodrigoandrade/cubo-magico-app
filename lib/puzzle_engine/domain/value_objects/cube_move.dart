import 'cube_face.dart';

/// Represents the rotation direction of a cube move.
enum MoveDirection { clockwise, counterClockwise, doubleTurn }

/// Represents a standard Singmaster move.
///
/// Examples:
/// - R: clockwise right face rotation.
/// - R': counter-clockwise right face rotation.
/// - R2: 180-degree right face rotation.
class CubeMove {
  const CubeMove({required this.face, required this.direction});

  /// Face affected by the movement.
  final CubeFace face;

  /// Rotation direction.
  final MoveDirection direction;

  /// Returns the standard Singmaster notation.
  String get notation {
    switch (direction) {
      case MoveDirection.clockwise:
        return face.notation;
      case MoveDirection.counterClockwise:
        return "${face.notation}'";
      case MoveDirection.doubleTurn:
        return '${face.notation}2';
    }
  }

  /// Returns the inverse of this movement.
  CubeMove get inverse {
    switch (direction) {
      case MoveDirection.clockwise:
        return CubeMove(face: face, direction: MoveDirection.counterClockwise);
      case MoveDirection.counterClockwise:
        return CubeMove(face: face, direction: MoveDirection.clockwise);
      case MoveDirection.doubleTurn:
        return this;
    }
  }

  @override
  String toString() => notation;

  @override
  bool operator ==(Object other) {
    return other is CubeMove &&
        other.face == face &&
        other.direction == direction;
  }

  @override
  int get hashCode => Object.hash(face, direction);
}
