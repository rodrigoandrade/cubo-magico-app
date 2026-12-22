/// Represents the six standard colors of a Rubik's Cube.
///
/// Each color has a default hexadecimal representation that can be
/// used by the visual renderer.
enum CubeColor {
  white(0xFFFFFFFF),
  yellow(0xFFFFD500),
  red(0xFFE53935),
  orange(0xFFFF8C00),
  blue(0xFF1565C0),
  green(0xFF2E7D32);

  /// Creates a cube color with its hexadecimal representation.
  const CubeColor(this.hexValue);

  /// The ARGB hexadecimal color value.
  final int hexValue;

  /// Returns the hexadecimal color as a string.
  String get hexString =>
      '#${hexValue.toRadixString(16).substring(2).toUpperCase()}';
}
