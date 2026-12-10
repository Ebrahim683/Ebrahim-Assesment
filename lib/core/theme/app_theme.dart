import 'package:material_ui/material_ui.dart';

import 'app_colors_extension.dart';

/// Central theme configuration for the Notices app.
///
/// Defines Material 3 light/dark themes using the brand palette:
/// - Primary: #0891B2
/// - Primary Container / Light Tint: #E6F6FA
/// - OnSurface / Dark Text: #0F2530
/// - Error: #E5484D
class AppTheme {
  AppTheme._();

  static const Color _primary = Color(0xFF0891B2);
  static const Color _primaryContainer = Color(0xFFE6F6FA);
  static const Color _onSurface = Color(0xFF0F2530);
  static const Color _error = Color(0xFFE5484D);

  /// Light theme with the brand palette and registered semantic color tokens.
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: Brightness.light,
      surface: Colors.white,
      onSurface: _onSurface,
      error: _error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w700),
        displayMedium: TextStyle(fontWeight: FontWeight.w700),
        displaySmall: TextStyle(fontWeight: FontWeight.w700),
        headlineLarge: TextStyle(fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
        titleSmall: TextStyle(fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(fontWeight: FontWeight.w500),
        bodySmall: TextStyle(fontWeight: FontWeight.w500),
        labelLarge: TextStyle(fontWeight: FontWeight.w600),
        labelMedium: TextStyle(fontWeight: FontWeight.w600),
        labelSmall: TextStyle(fontWeight: FontWeight.w600),
      ),
      extensions: [
        AppColorsExtension(
          unreadCardTint: _primaryContainer,
          unreadBadge: _primary,
          categoryPillBg: _primaryContainer,
          categoryPillText: _primary,
          retryAction: Color(0xFFF2B33D),
        ),
      ],
    );
  }

  /// Dark theme with the brand palette and registered semantic color tokens.
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: Brightness.dark,
      surface: const Color(0xFF0A1A21),
      onSurface: const Color(0xFFE6F4F8),
      error: _error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w700),
        displayMedium: TextStyle(fontWeight: FontWeight.w700),
        displaySmall: TextStyle(fontWeight: FontWeight.w700),
        headlineLarge: TextStyle(fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
        titleSmall: TextStyle(fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(fontWeight: FontWeight.w500),
        bodySmall: TextStyle(fontWeight: FontWeight.w500),
        labelLarge: TextStyle(fontWeight: FontWeight.w600),
        labelMedium: TextStyle(fontWeight: FontWeight.w600),
        labelSmall: TextStyle(fontWeight: FontWeight.w600),
      ),
      extensions: [
        AppColorsExtension(
          unreadCardTint: Color(0xFF0B2A3A),
          unreadBadge: Color(0xFF4FD1E5),
          categoryPillBg: Color(0xFF103A4A),
          categoryPillText: Color(0xFF7FD4E4),
          retryAction: Color(0xFFFFC85C),
        ),
      ],
    );
  }
}
