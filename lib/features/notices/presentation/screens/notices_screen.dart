import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/notices_controller.dart';
import '../widgets/notices_app_bar.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notice_rollback_snackbar.dart';
import '../widgets/notice_shimmer.dart';
import '../controllers/notices_state.dart';

/// Main notices screen integrating app bar, filters, list, and states.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider);

    // Listen for rollback errors and show a dark SnackBar with a Retry action.
    ref.listen(noticesControllerProvider.select((s) => s.value?.error), (
      _,
      error,
    ) {
      if (error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            NoticeRollbackSnackBar(
              context: context,
              message: 'error.markRead'.tr(),
              onRetry: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ref.read(noticesControllerProvider.notifier).retryFailedSave();
              },
            ),
          );
      }
    });

    return Scaffold(
      appBar: const NoticesAppBar(),
      body: state.when(
        loading: () => const SafeArea(child: NoticeListShimmer()),
        error: (Object error, StackTrace stackTrace) => SafeArea(
          child: Center(
            child: NoticeErrorView(
              onRetry: () async {
                final reloaded = await ref
                    .read(noticesControllerProvider.notifier)
                    .retryLoad();
                if (!reloaded && context.mounted) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('error.offline'.tr()),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                }
              },
            ),
          ),
        ),
        data: (noticesState) {
          final notices = noticesState.visibleNotices;
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  const NoticeFilterBar(),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => ref
                          .read(noticesControllerProvider.notifier)
                          .refreshSilently(),
                      child: notices.isEmpty
                          ? NoticeEmptyView(
                              isUnreadFilterActive:
                                  noticesState.filter == NoticeFilter.unread,
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                              itemCount: notices.length,
                              separatorBuilder: (_, _) =>
                                  SizedBox(height: 10.h),
                              itemBuilder: (_, index) {
                                final notice = notices[index];
                                return SwipeableNoticeCard(
                                  key: ValueKey<String>(notice.id),
                                  notice: notice,
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
