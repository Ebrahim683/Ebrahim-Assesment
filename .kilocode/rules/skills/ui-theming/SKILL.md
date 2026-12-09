---
name: ui-theming
description: Triggers whenever tasks involve UI styling, Material 3 ThemeData, ColorScheme, ThemeExtensions, flutter_screenutil responsive sizing, reusable UI widgets (AppButton, AppTextField), theme-derived AppShimmer, or memory-capped CachedNetworkImage wrappers.
globs: "lib/core/theme/**,lib/core/widgets/**,lib/features/**/presentation/widgets/**,lib/features/**/presentation/screens/**"
---

# UI Design System, Strict Theming & Responsive Layout Standards

This skill defines the technical rules, constraints, and standard implementations for styling, theming, responsive scaling, and design system components. The agent MUST strictly enforce these instructions for any UI rendering or styling task.

---

## 1. Zero-Hardcoding Color Policy (CRITICAL)

1. **NO Direct Palette Colors**: Never use `Colors.white`, `Colors.black`, `Colors.grey`, `Colors.blue`, or raw Hex codes (e.g. `Color(0xFF...)`) inside screens or widgets.
2. **NO Manual Dark Mode Checks**: Never write `isDark ? Colors.black : Colors.white` inside any presentation widget.
3. **Strict Source of Truth**: All colors MUST derive directly from `Theme.of(context).colorScheme` or custom `ThemeExtension`.
4. **Context Shortcuts**: Use `context.colorScheme.<token>` and `context.textTheme.<token>` for all styling lookups.

---

## 2. Theme Architecture & Custom ThemeExtensions

When the default Material 3 `ColorScheme` tokens are insufficient (e.g., custom success states, warnings, chat bubbles), extend the theme using `ThemeExtension`.

```dart
// lib/core/theme/app_colors_extension.dart
import 'package:flutter/material.dart';

@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color chatBubbleSender;
  final Color chatBubbleReceiver;

  const AppColorsExtension({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.chatBubbleSender,
    required this.chatBubbleReceiver,
  });

  @override
  AppColorsExtension copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? chatBubbleSender,
    Color? chatBubbleReceiver,
  }) {
    return AppColorsExtension(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      chatBubbleSender: chatBubbleSender ?? this.chatBubbleSender,
      chatBubbleReceiver: chatBubbleReceiver ?? this.chatBubbleReceiver,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      chatBubbleSender: Color.lerp(chatBubbleSender, other.chatBubbleSender, t)!,
      chatBubbleReceiver: Color.lerp(chatBubbleReceiver, other.chatBubbleReceiver, t)!,
    );
  }
}
```

```dart
// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'app_colors_extension.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF006492),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFC9E6FF),
      onPrimaryContainer: Color(0xFF001E2F),
      secondary: Color(0xFF50606E),
      onSecondary: Color(0xFFFFFFFF),
      surface: Color(0xFFF8F9FA),
      onSurface: Color(0xFF191C1E),
      surfaceContainerHighest: Color(0xFFDEE3E8),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      outline: Color(0xFF71787E),
      outlineVariant: Color(0xFFC1C7CE),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: const [
        AppColorsExtension(
          success: Color(0xFF1B873F),
          onSuccess: Color(0xFFFFFFFF),
          warning: Color(0xFFD97706),
          onWarning: Color(0xFFFFFFFF),
          chatBubbleSender: Color(0xFF006492),
          chatBubbleReceiver: Color(0xFFE2E8F0),
        ),
      ],
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8BCEFF),
      onPrimary: Color(0xFF00344E),
      primaryContainer: Color(0xFF004C6F),
      onPrimaryContainer: Color(0xFFC9E6FF),
      secondary: Color(0xFFB7C8D8),
      onSecondary: Color(0xFF22323F),
      surface: Color(0xFF111416),
      onSurface: Color(0xFFE1E2E5),
      surfaceContainerHighest: Color(0xFF41474D),
      surfaceContainerLowest: Color(0xFF0C0F11),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      outline: Color(0xFF8B9297),
      outlineVariant: Color(0xFF41474D),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: const [
        AppColorsExtension(
          success: Color(0xFF4ADE80),
          onSuccess: Color(0xFF052E16),
          warning: Color(0xFFFBBF24),
          onWarning: Color(0xFF451A03),
          chatBubbleSender: Color(0xFF004C6F),
          chatBubbleReceiver: Color(0xFF262C30),
        ),
      ],
    );
  }
}
```

---

## 3. Responsive Scaling Rules (`flutter_screenutil`)

The project uses `flutter_screenutil` to maintain proportional fidelity. Strict adherence to unit extensions is mandatory:

| Dimension / Element          | Extension    | Standard Usage                                                             | Anti-Pattern to AVOID                                                        |
| :--------------------------- | :----------- | :------------------------------------------------------------------------- | :--------------------------------------------------------------------------- |
| **Horizontal Space & Width** | `.w`         | `SizedBox(width: 12.w)`, `padding: EdgeInsets.symmetric(horizontal: 16.w)` | Never use `.h` for horizontal margins or padding.                            |
| **Vertical Space & Height**  | `.h`         | `SizedBox(height: 24.h)`, `height: 52.h`                                   | Never use `.w` for element heights.                                          |
| **Typography & Fonts**       | `.sp`        | `TextStyle(fontSize: 16.sp)`                                               | Never leave font sizes unscaled (e.g. `fontSize: 16`).                       |
| **Border Radii**             | `.r`         | `BorderRadius.circular(12.r)`                                              | Never mix `.w` and `.h` on border radii.                                     |
| **Square Icons / Avatars**   | `.r` or `.w` | `width: 40.r, height: 40.r`                                                | NEVER use `width: 40.w, height: 40.h` (causes oval warping on wide screens). |

---

## 4. Reusable Core Design Components

### A. Universal Button (`AppButton`)

Supports 4 Material 3 variants, dynamic theme colors, responsive dimensions, and loading states without third-party styling packages.

```dart
// lib/core/widgets/app_button.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum AppButtonVariant { primary, secondary, outline, text }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? icon;
  final AppButtonVariant variant;
  final double? width;
  final double? height;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isInteractive = onPressed != null && !isLoading;

    final childWidget = isLoading
        ? SizedBox(
            height: 20.r,
            width: 20.r,
            child: CircularProgressIndicator(
              strokeWidth: 2.2.r,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == AppButtonVariant.primary
                    ? colorScheme.onPrimary
                    : colorScheme.primary,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[icon!, SizedBox(width: 8.w)],
              Text(
                text,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
            ],
          );

    final resolvedWidth = width ?? double.infinity;
    final resolvedHeight = height ?? 48.h;

    return SizedBox(
      width: resolvedWidth,
      height: resolvedHeight,
      child: switch (variant) {
        AppButtonVariant.primary => FilledButton(
            onPressed: isInteractive ? onPressed : null,
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
            child: childWidget,
          ),
        AppButtonVariant.secondary => FilledButton.tonal(
            onPressed: isInteractive ? onPressed : null,
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
            child: childWidget,
          ),
        AppButtonVariant.outline => OutlinedButton(
            onPressed: isInteractive ? onPressed : null,
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: childWidget,
          ),
        AppButtonVariant.text => TextButton(
            onPressed: isInteractive ? onPressed : null,
            child: childWidget,
          ),
      },
    );
  }
}
```

### B. Standardized Text Form Field (`AppTextField`)

Provides automatic password toggling, responsive borders, theme-driven states, and validation.

```dart
// lib/core/widgets/app_text_field.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool isPassword;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final int maxLines;

  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.maxLines = 1,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 13.sp,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 6.h),
        ],
        TextFormField(
          controller: widget.controller,
          obscureText: _obscureText,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onChanged: widget.onChanged,
          enabled: widget.enabled,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 14.sp,
            color: colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.outline,
              fontSize: 14.sp,
            ),
            prefixIcon: widget.prefixIcon,
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: colorScheme.outline,
                      size: 20.r,
                    ),
                    onPressed: () => setState(() => _obscureText = !_obscureText),
                  )
                : widget.suffixIcon,
            filled: true,
            fillColor: widget.enabled
                ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.35)
                : colorScheme.surfaceContainerLowest,
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: colorScheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: colorScheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: colorScheme.primary, width: 1.5.r),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: colorScheme.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: colorScheme.error, width: 1.5.r),
            ),
          ),
        ),
      ],
    );
  }
}
```

---

## 5. Performance-Optimized Media & Feedback Widgets

### A. Theme-Derived Shimmer Skeleton (`AppShimmer`)

Shimmer effects MUST derive from container colors to blend seamlessly with both Dark and Light themes. Never hardcode grey or white tones.

```dart
// lib/core/widgets/app_shimmer.dart
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class AppShimmer extends StatelessWidget {
  final Widget child;

  const AppShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Shimmer.fromColors(
      baseColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
      highlightColor: colorScheme.surfaceContainerLowest.withValues(alpha: 0.85),
      period: const Duration(milliseconds: 1100),
      child: child,
    );
  }
}
```

### B. Memory-Bounded Network Image (`AppNetworkImage`)

Prevents Out-Of-Memory (OOM) crashes by enforcing `memCacheWidth` and `memCacheHeight` limits. Includes integrated theme shimmers and broken-image fallbacks.

```dart
// lib/core/widgets/app_network_image.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_shimmer.dart';

class AppNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Cache resize calculations: scale 2.5x of target dimensions to prevent pixelation on high-DPI screens
    final cacheW = width != null ? (width! * 2.5).toInt() : 600;
    final cacheH = height != null ? (height! * 2.5).toInt() : 600;

    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: cacheW,
      memCacheHeight: cacheH,
      maxHeightDiskCache: 1200,
      maxWidthDiskCache: 1200,
      placeholder: (context, url) => AppShimmer(
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: borderRadius,
          ),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: borderRadius,
        ),
        child: Icon(
          Icons.broken_image_outlined,
          color: colorScheme.outline,
          size: 24.r,
        ),
      ),
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
```

---

## 6. Widget Extraction & Granularity Rules

1. **Screen Size Threshold**: If any Screen file exceeds 200 lines, isolate child components into `features/<feature>/presentation/widgets/`.
2. **Class Widgets Only**: Extract using `class MyWidget extends StatelessWidget` with `const` constructors. NEVER write helper methods like `Widget _buildRow()`.
3. **Rebuild Boundaries**: Heavy or frequently recomputed elements (animations, countdowns, inputs) must be dedicated `StatelessWidget` / `ConsumerWidget` instances to isolate redraw boundaries.
