import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const Color background = Color(0xFF10141F);
  static const Color surface = Color(0xFF1B2230);
  static const Color primary = Color(0xFF7C9CFF);
  static const Color secondary = Color(0xFF40D6B0);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
