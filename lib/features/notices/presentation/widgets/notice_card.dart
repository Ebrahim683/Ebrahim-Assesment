import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../domain/entities/notice.dart';
import '../controllers/notices_controller.dart';

/// Card wrapped in a [Dismissible] that toggles the read state on a swipe.
///
/// The card always slides back, because the list keeps the same item: the
/// swipe changes a flag, it does not remove the notice.
class SwipeableNoticeCard extends ConsumerWidget {
  final Notice notice;

  const SwipeableNoticeCard({super.key, required this.notice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wasRead = notice.isRead;
    return Dismissible(
      key: ValueKey<String>('notice_${notice.id}'),
      direction: DismissDirection.horizontal,
      background: NoticeSwipeBackground(
        isRead: wasRead,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: NoticeSwipeBackground(
        isRead: wasRead,
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (direction) async {
        final previousIsRead = notice.isRead;
        final controller = ref.read(noticesControllerProvider.notifier);
        final saved = await controller.toggleReadStatus(notice);
        if (!context.mounted) return false;

        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        if (saved) {
          context.showSnackBar(
            message: previousIsRead
                ? 'marked_as_unread'.tr()
                : 'marked_as_read'.tr(),
            actionLabel: 'undo'.tr(),
            onActionPressed: () =>
                controller.setNoticeReadStatus(notice.id, previousIsRead),
          );
        } else {
          context.showSnackBar(
            message: previousIsRead
                ? 'error.markRead'.tr()
                : 'error.markUnread'.tr(),
          );
        }
        return false;
      },
      child: NoticeCard(notice: notice),
    );
  }
}

/// Themed swipe background: icon and label for mark read or mark unread.
class NoticeSwipeBackground extends StatelessWidget {
  final bool isRead;
  final Alignment alignment;

  const NoticeSwipeBackground({
    super.key,
    required this.isRead,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRead
                ? Icons.mark_email_unread_rounded
                : Icons.mark_email_read_rounded,
            size: 20.sp,
            color: colorScheme.primary,
          ),
          SizedBox(width: 6.w),
          Text(
            isRead ? 'swipe.markUnread'.tr() : 'swipe.markRead'.tr(),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// A notice card: category icon, title and metadata, unread marker, and
/// in-place expansion with the full body and attachment.
class NoticeCard extends ConsumerWidget {
  final Notice notice;

  const NoticeCard({super.key, required this.notice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expandedId = ref.watch(
      noticesControllerProvider.select((s) => s.value?.expandedNoticeId),
    );
    final isExpanded = expandedId == notice.id;
    final langCode = context.locale.languageCode;
    final colorScheme = context.colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          width: 1.r,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            ref.read(noticesControllerProvider.notifier).onNoticeTap(notice),
        child: Padding(
          padding: EdgeInsets.all(14.r),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NoticeSummaryRow(notice: notice, langCode: langCode),
                if (isExpanded)
                  NoticeExpansion(notice: notice, langCode: langCode),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The three-column row: category icon, title and metadata, unread marker.
class NoticeSummaryRow extends StatelessWidget {
  final Notice notice;
  final String langCode;

  const NoticeSummaryRow({
    super.key,
    required this.notice,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        NoticeCategoryIconBox(category: notice.category, isRead: notice.isRead),
        SizedBox(width: 12.w),
        Expanded(
          child: NoticeTitleBlock(notice: notice, langCode: langCode),
        ),
        if (!notice.isRead)
          Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: Text(
              'badge.new'.tr(),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: context.colorScheme.primary,
              ),
            ),
          ),
      ],
    );
  }
}

/// Rounded square with a tinted background and the category icon.
class NoticeCategoryIconBox extends StatelessWidget {
  final String category;
  final bool isRead;

  const NoticeCategoryIconBox({
    super.key,
    required this.category,
    required this.isRead,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Container(
      width: 44.r,
      height: 44.r,
      decoration: BoxDecoration(
        color: isRead
            ? colorScheme.surfaceContainerHighest
            : colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(
        _categoryIcon(category),
        size: 22.sp,
        color: isRead
            ? colorScheme.onSurface.withValues(alpha: 0.35)
            : colorScheme.primary,
      ),
    );
  }
}

/// Title and the "relative time · category" metadata line.
class NoticeTitleBlock extends StatelessWidget {
  final Notice notice;
  final String langCode;

  const NoticeTitleBlock({
    super.key,
    required this.notice,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isRead = notice.isRead;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          notice.localizedTitle(langCode),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15.sp,
            height: 1.3,
            fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
            color: isRead
                ? colorScheme.onSurface.withValues(alpha: 0.45)
                : colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          '${relativeTimeLabel(notice.publishedAt)} · '
          '${categoryLabel(notice.category)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface.withValues(alpha: isRead ? 0.35 : 0.5),
          ),
        ),
      ],
    );
  }
}

/// Expanded body text and optional attachment chip, shown below the row.
class NoticeExpansion extends StatelessWidget {
  final Notice notice;
  final String langCode;

  const NoticeExpansion({
    super.key,
    required this.notice,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    final attachmentUrl = notice.attachmentUrl;
    final attachmentLabel =
        notice.localizedAttachmentLabel(langCode) ?? 'attachment.view'.tr();
    return Padding(
      padding: EdgeInsets.only(top: 10.h, left: 56.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notice.localizedBody(langCode),
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.4,
              color: context.colorScheme.onSurface.withValues(alpha: 0.75),
            ),
          ),
          if (attachmentUrl != null && attachmentUrl.isNotEmpty) ...[
            SizedBox(height: 10.h),
            AttachmentChip(url: attachmentUrl, label: attachmentLabel),
          ],
        ],
      ),
    );
  }
}

/// Pill-shaped attachment chip. Tapping it shows a safe preview sheet, so a
/// missing browser cannot break the app.
class AttachmentChip extends StatelessWidget {
  final String url;
  final String label;

  const AttachmentChip({super.key, required this.url, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final radius = BorderRadius.circular(20.r);
    return Material(
      color: colorScheme.primaryContainer,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => AttachmentPreviewSheet(url: url, label: label),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.attach_file_rounded,
                size: 15.sp,
                color: colorScheme.primary,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet preview of an attachment link.
class AttachmentPreviewSheet extends StatelessWidget {
  final String url;
  final String label;

  const AttachmentPreviewSheet({
    super.key,
    required this.url,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.link_rounded,
                  size: 20.sp,
                  color: colorScheme.primary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              url,
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.4,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Category icon for the leading box.
IconData _categoryIcon(String category) {
  switch (category) {
    case 'classes':
      return Icons.videocam_rounded;
    case 'general':
      return Icons.description_rounded;
    case 'exams':
    default:
      return Icons.campaign_rounded;
  }
}

/// Localized short category label.
String categoryLabel(String category) {
  switch (category) {
    case 'classes':
      return 'category.classes'.tr();
    case 'exams':
      return 'category.exams'.tr();
    case 'general':
      return 'category.general'.tr();
    default:
      return category;
  }
}

/// Short relative time: "just now", "5 min ago", "2 h ago", "Yesterday", "Mon".
String relativeTimeLabel(DateTime dateTime) {
  final now = DateTime.now();
  final local = dateTime.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final dayDiff = today.difference(day).inDays;

  if (dayDiff <= 0) {
    final diff = now.difference(local);
    if (diff.inMinutes < 1) {
      return 'time.justNow'.tr();
    }
    if (diff.inMinutes < 60) {
      return 'time.minutesAgo'.tr().replaceFirst(
        '{{count}}',
        diff.inMinutes.toString(),
      );
    }
    return 'time.hoursAgo'.tr().replaceFirst(
      '{{count}}',
      diff.inHours.toString(),
    );
  }
  if (dayDiff == 1) {
    return 'time.yesterday'.tr();
  }
  if (dayDiff < 7) {
    return _weekdayLabel(local.weekday);
  }
  return '${_monthLabel(local.month)} ${local.day}';
}

String _weekdayLabel(int weekday) {
  const keys = [
    'time.weekdayMon',
    'time.weekdayTue',
    'time.weekdayWed',
    'time.weekdayThu',
    'time.weekdayFri',
    'time.weekdaySat',
    'time.weekdaySun',
  ];
  return keys[(weekday - 1).clamp(0, 6)].tr();
}

String _monthLabel(int month) {
  const keys = [
    'time.monthJan',
    'time.monthFeb',
    'time.monthMar',
    'time.monthApr',
    'time.monthMay',
    'time.monthJun',
    'time.monthJul',
    'time.monthAug',
    'time.monthSep',
    'time.monthOct',
    'time.monthNov',
    'time.monthDec',
  ];
  return keys[(month - 1).clamp(0, 11)].tr();
}
