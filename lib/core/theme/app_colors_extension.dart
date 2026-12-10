import 'package:material_ui/material_ui.dart';

/// Semantic color tokens consumed by presentation layers instead of raw colors.
///
/// Registered in both light and dark [ThemeData] via [ThemeData.extensions].
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color unreadCardTint;
  final Color unreadBadge;
  final Color categoryPillBg;
  final Color categoryPillText;
  final Color retryAction;

  const AppColorsExtension({
    required this.unreadCardTint,
    required this.unreadBadge,
    required this.categoryPillBg,
    required this.categoryPillText,
    required this.retryAction,
  });

  @override
  AppColorsExtension copyWith({
    Color? unreadCardTint,
    Color? unreadBadge,
    Color? categoryPillBg,
    Color? categoryPillText,
    Color? retryAction,
  }) {
    return AppColorsExtension(
      unreadCardTint: unreadCardTint ?? this.unreadCardTint,
      unreadBadge: unreadBadge ?? this.unreadBadge,
      categoryPillBg: categoryPillBg ?? this.categoryPillBg,
      categoryPillText: categoryPillText ?? this.categoryPillText,
      retryAction: retryAction ?? this.retryAction,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      unreadCardTint: Color.lerp(unreadCardTint, other.unreadCardTint, t)!,
      unreadBadge: Color.lerp(unreadBadge, other.unreadBadge, t)!,
      categoryPillBg: Color.lerp(categoryPillBg, other.categoryPillBg, t)!,
      categoryPillText: Color.lerp(
        categoryPillText,
        other.categoryPillText,
        t,
      )!,
      retryAction: Color.lerp(retryAction, other.retryAction, t)!,
    );
  }
}
