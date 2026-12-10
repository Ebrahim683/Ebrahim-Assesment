import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/utils/context_extensions.dart';

/// Shimmer skeleton placeholders shown while notices load.
class NoticeListShimmer extends StatelessWidget {
  const NoticeListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemBuilder: (BuildContext _, int index) => const NoticeShimmerRow(),
    );
  }
}

/// Single notice shimmer row with icon box and two text bars.
class NoticeShimmerRow extends StatelessWidget {
  const NoticeShimmerRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.colorScheme.surfaceContainerHighest,
      highlightColor: context.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48.w,
              height: 48.h,
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 16.h,
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 60.w,
                    height: 14.h,
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state view: caught-up state for the Unread filter, otherwise no
/// notices yet.
class NoticeEmptyView extends StatelessWidget {
  final bool isUnreadFilterActive;

  const NoticeEmptyView({super.key, required this.isUnreadFilterActive});

  @override
  Widget build(BuildContext context) {
    if (isUnreadFilterActive) {
      return const CaughtUpView();
    }
    return const NoNoticesView();
  }
}

/// Scrollable shell so pull-to-refresh works while the list is empty.
class _EmptyStateLayout extends StatelessWidget {
  final Widget child;

  const _EmptyStateLayout({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular primary-tinted icon badge used by the empty states.
class _EmptyStateBadge extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const _EmptyStateBadge({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88.r,
      height: 88.r,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Icon(icon, size: 40.sp, color: iconColor),
    );
  }
}

/// "You're all caught up" empty state.
class CaughtUpView extends StatelessWidget {
  const CaughtUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return _EmptyStateLayout(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _EmptyStateBadge(
            icon: Icons.done_all_rounded,
            backgroundColor: context.colorScheme.primaryContainer,
            iconColor: context.colorScheme.primary,
          ),
          SizedBox(height: 16.h),
          Text(
            'empty.caughtUp'.tr(),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: context.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            'empty.caughtUpSubtitle'.tr(),
            style: TextStyle(
              fontSize: 14.sp,
              color: context.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// "No notices yet" empty state with megaphone icon.
class NoNoticesView extends StatelessWidget {
  const NoNoticesView({super.key});

  @override
  Widget build(BuildContext context) {
    return _EmptyStateLayout(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _EmptyStateBadge(
            icon: Icons.campaign_rounded,
            backgroundColor: context.colorScheme.surfaceContainerHighest,
            iconColor: context.colorScheme.onSurfaceVariant,
          ),
          SizedBox(height: 16.h),
          Text(
            'empty.noNotices'.tr(),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: context.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            'empty.subtitle'.tr(),
            style: TextStyle(
              fontSize: 14.sp,
              color: context.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Error state view with Retry button.
class NoticeErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const NoticeErrorView({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 64.sp,
            color: context.colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'error.load'.tr(),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'error.connection'.tr(),
            style: TextStyle(
              fontSize: 14.sp,
              color: context.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: onRetry, child: Text('retry'.tr())),
        ],
      ),
    );
  }
}
