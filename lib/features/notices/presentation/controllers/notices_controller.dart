import 'package:ebrahim_assesmnent/core/errors/failures.dart';
import 'package:ebrahim_assesmnent/features/notices/data/repositories/notice_repository_provider.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/entities/notice.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/repositories/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notices_state.dart';

part 'notices_controller.g.dart';

@riverpod
class NoticesController extends _$NoticesController {
  late final NoticeRepository _repository;

  NoticesState? get _current =>
      state.maybeWhen(data: (s) => s, orElse: () => null);

  @override
  FutureOr<NoticesState> build() async {
    _repository = ref.read(noticeRepositoryProvider);
    return _loadNotices();
  }

  Future<NoticesState> _loadNotices() async {
    final current = _current;
    final notices = await _repository.getNotices(
      unreadOnly: current?.filter == NoticeFilter.unread,
    );
    return current?.copyWith(notices: notices) ?? _initial(notices: notices);
  }

  NoticesState _initial({required List<Notice> notices}) {
    return NoticesState(
      notices: notices,
      filter: NoticeFilter.all,
      selectedCategory: null,
      expandedNoticeId: null,
      inFlightReadIds: const {},
      isMarkingAllRead: false,
      failNextArmed: false,
      error: null,
    );
  }

  /// Silent pull-to-refresh: keeps current notices visible while reloading in
  /// the background (no full-screen skeleton).
  Future<void> refreshSilently() async {
    final updated = await AsyncValue.guard(() => _loadNotices());
    if (updated.hasValue) {
      state = updated;
    }
  }

  /// In-place expand + optimistic mark-as-read with rollback on failure.
  Future<void> onNoticeTap(Notice notice) async {
    final current = _current;
    if (current == null) return;

    final isExpanded = current.expandedNoticeId == notice.id;
    final nextExpanded = isExpanded ? null : notice.id;
    final base = current.copyWith(error: null, expandedNoticeId: nextExpanded);

    if (!notice.isRead && !current.inFlightReadIds.contains(notice.id)) {
      final optimistic = base.copyWith(
        inFlightReadIds: {...current.inFlightReadIds, notice.id},
        notices: current.notices.map((item) {
          if (item.id == notice.id) {
            return item.copyWith(isRead: true);
          }
          return item;
        }).toList(),
      );
      state = AsyncValue.data(optimistic);

      try {
        await _repository.markAsRead(notice.id);
        final after = _current;
        if (after != null) {
          state = AsyncValue.data(
            after.copyWith(
              inFlightReadIds: after.inFlightReadIds..remove(notice.id),
            ),
          );
        }
      } on Failure catch (failure) {
        final rolledBack = _current ?? current;
        state = AsyncValue.data(
          rolledBack.copyWith(
            inFlightReadIds: rolledBack.inFlightReadIds..remove(notice.id),
            notices: rolledBack.notices.map((item) {
              if (item.id == notice.id) {
                return item.copyWith(isRead: false);
              }
              return item;
            }).toList(),
            error: failure,
          ),
        );
      }
    } else {
      state = AsyncValue.data(base);
    }
  }

  /// Optimistic mark-all-read with double-tap guard and rollback on failure.
  Future<void> markAllRead() async {
    final current = _current;
    if (current == null || current.isMarkingAllRead) return;

    final snapshot = current.notices;
    state = AsyncValue.data(
      current.copyWith(
        isMarkingAllRead: true,
        notices: snapshot.map((item) => item.copyWith(isRead: true)).toList(),
      ),
    );

    try {
      await _repository.markAllAsRead();
      final after = _current;
      if (after != null) {
        state = AsyncValue.data(after.copyWith(isMarkingAllRead: false));
      }
    } on Failure catch (failure) {
      state = AsyncValue.data(
        current.copyWith(
          isMarkingAllRead: false,
          notices: snapshot,
          error: failure,
        ),
      );
    }
  }

  void setFilter(NoticeFilter filter) {
    final current = _current;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(filter: filter, error: null));
  }

  void setCategory(String? category) {
    final current = _current;
    if (current == null) return;
    state = AsyncValue.data(
      current.copyWith(selectedCategory: category, error: null),
    );
  }

  void toggleDebugFailure() {
    final current = _current;
    if (current == null) return;
    final next = !current.failNextArmed;
    state = AsyncValue.data(current.copyWith(failNextArmed: next, error: null));
    _repository.setFailNextRequest(next);
  }
}
