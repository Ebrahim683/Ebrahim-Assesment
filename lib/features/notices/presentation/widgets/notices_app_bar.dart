import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/utils/context_extensions.dart';
import '../controllers/notices_controller.dart';

/// Header with the Notices title, a Mark all read action, and compact
/// language, theme, and debug controls.
class NoticesAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const NoticesAppBar({super.key});

  static const double _toolbarHeight = 72;

  @override
  Size get preferredSize => Size.fromHeight(_toolbarHeight.h);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(
      noticesControllerProvider.select((s) => s.value?.unreadCount ?? 0),
    );
    final isMarkingAllRead = ref.watch(
      noticesControllerProvider.select(
        (s) => s.value?.isMarkingAllRead ?? false,
      ),
    );

    return AppBar(
      toolbarHeight: _toolbarHeight.h,
      backgroundColor: context.colorScheme.surface,
      surfaceTintColor: context.colorScheme.surface,
      elevation: 0,
      title: Text(
        'title'.tr(),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: context.colorScheme.onSurface,
        ),
      ),
      actionsPadding: EdgeInsets.only(right: 12.w),
      actions: [
        MarkAllReadButton(enabled: unreadCount > 0 && !isMarkingAllRead),
        SizedBox(width: 2.w),
        const _LanguageSwitcher(),
        const _ThemeToggle(),
        const _ResetButton(),
        const _FailureToggle(),
      ],
    );
  }
}

/// Teal text action that marks every notice as read.
class MarkAllReadButton extends ConsumerWidget {
  final bool enabled;

  const MarkAllReadButton({super.key, required this.enabled});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton(
      onPressed: enabled
          ? () => ref.read(noticesControllerProvider.notifier).markAllRead()
          : null,
      style: TextButton.styleFrom(
        foregroundColor: context.colorScheme.primary,
        disabledForegroundColor: context.colorScheme.onSurface.withValues(
          alpha: 0.35,
        ),
        textStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Text('markAllRead'.tr()),
    );
  }
}

/// Switches the app locale between English and Bangla.
class _LanguageSwitcher extends ConsumerWidget {
  const _LanguageSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBangla = context.locale.languageCode == 'bn';
    return IconButton(
      onPressed: () => context.setLocale(Locale(isBangla ? 'en' : 'bn')),
      style: _compactIconButtonStyle(context),
      icon: Text(
        isBangla ? 'BN' : 'EN',
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: context.colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// Toggles the theme mode between system, light, and dark.
class _ThemeToggle extends ConsumerWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(themeModeProvider);
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final icon = isDark ? Icons.light_mode : Icons.dark_mode;

    return IconButton(
      onPressed: () => ref.read(themeModeProvider.notifier).toggle(brightness),
      style: _compactIconButtonStyle(context),
      icon: Icon(icon, size: 18.sp, color: context.colorScheme.onSurface),
    );
  }
}

/// Clears the saved read states and reloads the initial notices.
class _ResetButton extends ConsumerWidget {
  const _ResetButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      onPressed: () =>
          ref.read(noticesControllerProvider.notifier).resetAllNotices(),
      tooltip: 'resetNotices'.tr(),
      style: _compactIconButtonStyle(context),
      icon: Icon(
        Icons.restart_alt_rounded,
        size: 18.sp,
        color: context.colorScheme.onSurface,
      ),
    );
  }
}

/// Debug switch: arms one simulated failure.
///
/// While armed, the very next load or save fails once, so the error view or
/// the optimistic rollback can be shown. The icon turns red while armed.
class _FailureToggle extends ConsumerWidget {
  const _FailureToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final armed = ref.watch(
      noticesControllerProvider.select(
        (s) => s.value?.isNextRequestArmed ?? false,
      ),
    );

    return Semantics(
      label: 'debug.simulateError'.tr(),
      button: true,
      child: IconButton(
        onPressed: () =>
            ref.read(noticesControllerProvider.notifier).toggleNextFailure(),
        style: _compactIconButtonStyle(context),
        icon: Icon(
          armed ? Icons.bug_report_rounded : Icons.bug_report_outlined,
          size: 18.sp,
          color: armed
              ? context.colorScheme.error
              : context.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

/// Shared compact style for the header icon buttons.
ButtonStyle _compactIconButtonStyle(BuildContext context) {
  return IconButton.styleFrom(
    padding: EdgeInsets.all(6.r),
    minimumSize: Size(32.r, 32.r),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.compact,
    foregroundColor: context.colorScheme.onSurface,
  );
}
