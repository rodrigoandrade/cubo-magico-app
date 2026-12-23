import 'cube_color.dart';

/// Represents one of the six faces of a standard Rubik's Cube.
///
/// The coordinate system follows these conventions:
/// - X: positive points to the right.
/// - Y: positive points upward.
/// - Z: positive points to the front.
enum CubeFace {
  up(
    notation: 'U',
    centerColor: CubeColor.white,
    normalX: 0,
    normalY: 1,
    normalZ: 0,
  ),
  down(
    notation: 'D',
    centerColor: CubeColor.yellow,
    normalX: 0,
    normalY: -1,
    normalZ: 0,
  ),
  left(
    notation: 'L',
    centerColor: CubeColor.orange,
    normalX: -1,
    normalY: 0,
    normalZ: 0,
  ),
  right(
    notation: 'R',
    centerColor: CubeColor.red,
    normalX: 1,
    normalY: 0,
    normalZ: 0,
  ),
  front(
    notation: 'F',
    centerColor: CubeColor.green,
    normalX: 0,
    normalY: 0,
    normalZ: 1,
  ),
  back(
    notation: 'B',
    centerColor: CubeColor.blue,
    normalX: 0,
    normalY: 0,
    normalZ: -1,
  );

  /// Creates a cube face.
  const CubeFace({
    required this.notation,
    required this.centerColor,
    required this.normalX,
    required this.normalY,
    required this.normalZ,
  });

  /// Standard face notation.
  final String notation;

  /// Default color of the center sticker.
  final CubeColor centerColor;

  /// X component of the face normal.
  final int normalX;

  /// Y component of the face normal.
  final int normalY;

  /// Z component of the face normal.
  final int normalZ;
}
