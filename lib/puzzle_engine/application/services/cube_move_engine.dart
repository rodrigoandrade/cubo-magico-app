import '../../domain/entities/cube.dart';
import '../../domain/geometry/cube_geometry.dart';
import '../../domain/geometry/cube_rotation.dart';
import '../../domain/geometry/facelet_position.dart';
import '../../domain/geometry/vector3.dart';
import '../../domain/value_objects/cube_face.dart';
import '../../domain/value_objects/cube_move.dart';

/// Applies face rotations to an immutable Rubik's Cube.
///
/// The engine uses the cube geometry to identify and rotate all facelets
/// belonging to the selected layer.
///
/// The original cube is never modified. Every operation returns a new cube.
class CubeMoveEngine {
  /// Creates a cube move engine.
  const CubeMoveEngine();

  /// Applies a single move to [cube].
  ///
  /// The move follows standard Singmaster notation:
  /// - Clockwise: R, U, F, L, D, B
  /// - Counterclockwise: R', U', F', L', D', B'
  /// - Double turn: R2, U2, F2, L2, D2, B2
  ///
  /// Returns a new [Cube] with the requested rotation applied.
  Cube applyMove(Cube cube, CubeMove move) {
    final faceNormal = _faceNormal(move.face);
    final axis = _rotationAxis(move.face);
    final normalSign = _normalSign(faceNormal, axis);

    final quarterTurns = switch (move.direction) {
      MoveDirection.clockwise => -normalSign,
      MoveDirection.counterClockwise => normalSign,
      MoveDirection.doubleTurn => 2,
    };

    final geometry = CubeGeometry.allFacelets;
    final originalFacelets = cube.facelets;
    final updatedFacelets = List.of(originalFacelets);

    for (var sourceIndex = 0; sourceIndex < geometry.length; sourceIndex++) {
      final sourcePosition = geometry[sourceIndex];

      // Only facelets belonging to the selected outer layer are rotated.
      if (sourcePosition.position.dot(faceNormal) != 1) {
        continue;
      }

      final rotatedPosition = _rotate(
        sourcePosition.position,
        axis,
        quarterTurns,
      );

      final rotatedNormal = _rotate(sourcePosition.normal, axis, quarterTurns);

      final destination = FaceletPosition(
        position: rotatedPosition,
        normal: rotatedNormal,
      );

      final destinationIndex = geometry.indexOf(destination);

      if (destinationIndex == -1) {
        throw StateError(
          'Rotated facelet has no matching destination: $destination',
        );
      }

      updatedFacelets[destinationIndex] = originalFacelets[sourceIndex];
    }

    return Cube(updatedFacelets);
  }

  /// Applies a sequence of [moves] to [cube].
  ///
  /// Each move is applied to the result of the previous move.
  /// The original cube remains unchanged.
  Cube applyMoves(Cube cube, List<CubeMove> moves) {
    var result = cube;

    for (final move in moves) {
      result = applyMove(result, move);
    }

    return result;
  }

  /// Determines the rotation axis for the selected face.
  ///
  /// The axis is always one of the positive Cartesian coordinate axes.
  Vector3 _rotationAxis(CubeFace face) {
    return switch (face) {
      CubeFace.left || CubeFace.right => const Vector3(1, 0, 0),
      CubeFace.up || CubeFace.down => const Vector3(0, 1, 0),
      CubeFace.front || CubeFace.back => const Vector3(0, 0, 1),
    };
  }

  /// Returns the sign of the selected face normal along [axis].
  int _normalSign(Vector3 normal, Vector3 axis) {
    final component = normal.dot(axis);

    if (component == 1) return 1;
    if (component == -1) return -1;

    throw StateError('Face normal $normal does not match rotation axis $axis.');
  }

  /// Rotates [vector] around [axis] by the specified quarter turns.
  Vector3 _rotate(Vector3 vector, Vector3 axis, int quarterTurns) {
    if (axis.x != 0) {
      return CubeRotation.rotateX(vector, quarterTurns);
    }

    if (axis.y != 0) {
      return CubeRotation.rotateY(vector, quarterTurns);
    }

    return CubeRotation.rotateZ(vector, quarterTurns);
  }

  /// Returns the outward normal vector of the selected face.
  Vector3 _faceNormal(CubeFace face) {
    return switch (face) {
      CubeFace.up => const Vector3(0, 1, 0),
      CubeFace.down => const Vector3(0, -1, 0),
      CubeFace.left => const Vector3(-1, 0, 0),
      CubeFace.right => const Vector3(1, 0, 0),
      CubeFace.front => const Vector3(0, 0, 1),
      CubeFace.back => const Vector3(0, 0, -1),
    };
  }
}
