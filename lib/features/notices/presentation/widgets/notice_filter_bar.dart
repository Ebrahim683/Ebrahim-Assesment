import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_extensions.dart';
import '../controllers/notices_controller.dart';
import '../controllers/notices_state.dart';

/// Pill-shaped filter chips: All, Unread (with count), and categories.
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(
      noticesControllerProvider.select(
        (s) => s.value?.filter ?? NoticeFilter.all,
      ),
    );
    final selectedCategory = ref.watch(
      noticesControllerProvider.select((s) => s.value?.selectedCategory),
    );
    final unreadCount = ref.watch(
      noticesControllerProvider.select((s) => s.value?.unreadCount ?? 0),
    );

    final unreadLabel = unreadCount > 0
        ? '${'filter.unread'.tr()} ($unreadCount)'
        : 'filter.unread'.tr();

    return Padding(
      padding: EdgeInsets.fromLTRB(0, 4.h, 0, 12.h),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          NoticeFilterChip(
            label: 'filter.all'.tr(),
            selected: filter == NoticeFilter.all && selectedCategory == null,
            onTap: () {
              ref
                  .read(noticesControllerProvider.notifier)
                  .setFilter(NoticeFilter.all);
              ref.read(noticesControllerProvider.notifier).setCategory(null);
            },
          ),
          NoticeFilterChip(
            label: unreadLabel,
            selected: filter == NoticeFilter.unread && selectedCategory == null,
            onTap: () {
              ref
                  .read(noticesControllerProvider.notifier)
                  .setFilter(NoticeFilter.unread);
              ref.read(noticesControllerProvider.notifier).setCategory(null);
            },
          ),
          NoticeFilterChip(
            label: 'category.exams'.tr(),
            selected: selectedCategory == 'exams',
            onTap: () => ref
                .read(noticesControllerProvider.notifier)
                .selectCategory('exams'),
          ),
          NoticeFilterChip(
            label: 'category.classes'.tr(),
            selected: selectedCategory == 'classes',
            onTap: () => ref
                .read(noticesControllerProvider.notifier)
                .selectCategory('classes'),
          ),
          NoticeFilterChip(
            label: 'category.general'.tr(),
            selected: selectedCategory == 'general',
            onTap: () => ref
                .read(noticesControllerProvider.notifier)
                .selectCategory('general'),
          ),
        ],
      ),
    );
  }
}

/// A single pill filter chip with solid primary fill when selected.
class NoticeFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const NoticeFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final borderRadius = BorderRadius.circular(20.r);

    return Material(
      color: selected
          ? colorScheme.primary
          : colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: selected ? colorScheme.primary : colorScheme.outlineVariant,
          width: 1.r,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
