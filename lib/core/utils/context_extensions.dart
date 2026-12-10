import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors_extension.dart';

/// Shortcuts for theme data read directly from [BuildContext].
extension ContextColors on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  AppColorsExtension get appColors {
    final extension = Theme.of(this).extension<AppColorsExtension>();
    if (extension == null) {
      throw FlutterError(
        'AppColorsExtension is not registered in the current ThemeData. '
        'Ensure AppTheme.lightTheme/darkTheme are used in MaterialApp.',
      );
    }
    return extension;
  }
}

/// SnackBar helpers on [BuildContext].
extension SnackBarX on BuildContext {
  /// Displays a floating [SnackBar] with an optional [SnackBarAction] (e.g.
  /// UNDO or Retry). Safe to call from any [BuildContext] that has a
  /// [ScaffoldMessenger] in scope.
  void showSnackBar({
    required String message,
    String? actionLabel,
    VoidCallback? onActionPressed,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
        duration: duration,
        action: actionLabel != null && onActionPressed != null
            ? SnackBarAction(label: actionLabel, onPressed: onActionPressed)
            : null,
      ),
    );
  }
}
