import 'package:flutter_test/flutter_test.dart';

import 'package:cubo_magico/puzzle_engine/domain/value_objects/cube_color.dart';

void main() {
  group('CubeColor', () {
    test('should contain exactly six colors', () {
      expect(CubeColor.values.length, 6);
    });

    test('should return the correct hexadecimal value', () {
      expect(CubeColor.white.hexValue, 0xFFFFFFFF);
      expect(CubeColor.yellow.hexValue, 0xFFFFD500);
      expect(CubeColor.red.hexValue, 0xFFE53935);
      expect(CubeColor.orange.hexValue, 0xFFFF8C00);
      expect(CubeColor.blue.hexValue, 0xFF1565C0);
      expect(CubeColor.green.hexValue, 0xFF2E7D32);
    });

    test('should return the correct hexadecimal string', () {
      expect(CubeColor.white.hexString, '#FFFFFF');
      expect(CubeColor.red.hexString, '#E53935');
      expect(CubeColor.blue.hexString, '#1565C0');
    });
  });
}
