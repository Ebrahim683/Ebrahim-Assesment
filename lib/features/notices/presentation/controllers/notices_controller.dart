import 'package:ebrahim_assesmnent/core/errors/failures.dart';
import 'package:ebrahim_assesmnent/core/network/connectivity_providers.dart';
import 'package:ebrahim_assesmnent/features/notices/data/repositories/notice_repository_provider.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/entities/notice.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/repositories/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notices_state.dart';

part 'notices_controller.g.dart';

/// No automatic retry: the error state must stay until the user taps Retry.
Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(retry: _noRetry)
class NoticesController extends _$NoticesController {
  late NoticeRepository _repository;

  /// A failure that waits until the running load finishes.
  Failure? _deferredFailure;
  bool _isFlushScheduled = false;

  /// The save that failed last, so RETRY can run that same save again.
  String? _failedReadId;
  bool _failedMarkAll = false;

  NoticesState? get _current =>
      state.maybeWhen(data: (s) => s, orElse: () => null);

  @override
  Future<NoticesState> build() async {
    _repository = ref.read(noticeRepositoryProvider);

    // Losing the connection shows the error state at once. Getting the
    // connection back does not reload: the user taps Retry.
    ref.listen(isOnlineStreamProvider, (previous, next) {
      switch (next.value) {
        case false:
          _showNetworkError();
        case true:
          _deferredFailure = null;
        case null:
          break;
      }
    });

    final loaded = await _loadNotices();
    _applyDeferredFailure();
    return loaded;
  }

  /// The state cannot become an error while the load future is pending, so a
  /// failure that arrives during the load waits for the load to settle.
  void _applyDeferredFailure() {
    if (_deferredFailure == null || _isFlushScheduled) return;
    _isFlushScheduled = true;

    Future<void>(() async {
      var attempts = 0;
      while (ref.mounted && state.isLoading && !state.hasValue) {
        if (attempts++ > 200) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      _isFlushScheduled = false;
      if (!ref.mounted) return;

      final failure = _deferredFailure;
      _deferredFailure = null;
      if (failure == null || !state.hasValue) return;
      state = AsyncError(failure, StackTrace.current);
    });
  }

  /// Shows the full-screen error state, now or as soon as the load ends.
  void _showNetworkError() {
    const failure = Failure.network();
    if (state.isLoading) {
      _deferredFailure = failure;
      _applyDeferredFailure();
      return;
    }
    if (state is AsyncError) return;
    state = AsyncError(failure, StackTrace.current);
  }

  /// Retries the load from the error state.
  ///
  /// Shows the skeleton shimmer while the fetch runs. Returns `false` when the
  /// device is still offline, so the caller can show a SnackBar.
  Future<bool> retryLoad() async {
    final online = await ref.read(connectivityServiceProvider).checkNow();
    if (!online) {
      _showNetworkError();
      return false;
    }

    final current = _current;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final notices = await _repository.getNotices(
        unreadOnly: current?.filter == NoticeFilter.unread,
      );
      return current?.copyWith(
            notices: notices,
            isNextRequestArmed: false,
            error: null,
          ) ??
          _initial(notices: notices);
    });
    return true;
  }

  Future<NoticesState> _loadNotices() async {
    final current = _current;
    final notices = await _repository.getNotices(
      unreadOnly: current?.filter == NoticeFilter.unread,
    );

    // The connection dropped (or the debug button was tapped) while the first
    // load was still running, so this load ends in the error state.
    final deferred = _deferredFailure;
    _deferredFailure = null;
    if (deferred != null) throw deferred;

    // A request ran, so the one-shot failure flag is no longer armed.
    return current?.copyWith(notices: notices, isNextRequestArmed: false) ??
        _initial(notices: notices);
  }

  NoticesState _initial({required List<Notice> notices}) {
    return NoticesState(
      notices: notices,
      filter: NoticeFilter.all,
      selectedCategory: null,
      expandedNoticeId: null,
      inFlightReadIds: const {},
      isMarkingAllRead: false,
      isNextRequestArmed: false,
      error: null,
    );
  }

  /// Clears the saved read states, then reloads the initial mock data.
  ///
  /// The state goes back to loading, so the skeleton shimmer shows while the
  /// fresh notices load.
  Future<void> resetAllNotices() async {
    await _repository.resetReadStates();

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final notices = await _repository.getNotices();
      return _initial(notices: notices);
    });
  }

  /// Silent pull-to-refresh: keeps current notices visible while reloading in
  /// the background (no full-screen skeleton).
  Future<void> refreshSilently() async {
    final updated = await AsyncValue.guard(() => _loadNotices());
    if (updated.hasValue) {
      state = updated;
      return;
    }

    // A failed load (a broken connection, or the armed debug failure) shows the
    // error view, so the user can tap Retry.
    final failure = updated.error;
    if (failure is Failure) {
      state = AsyncError(failure, updated.stackTrace ?? StackTrace.current);
    } else {
      _disarm();
    }
  }

  /// Clears the armed flag after a request ran and failed.
  void _disarm() {
    final current = _current;
    if (current == null || !current.isNextRequestArmed) return;
    state = AsyncValue.data(current.copyWith(isNextRequestArmed: false));
  }

  /// Returns a copy of [ids] without [id]. Freezed state sets are unmodifiable,
  /// so they must be copied before they are changed.
  Set<String> _withoutId(Set<String> ids, String id) => {...ids}..remove(id);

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
              inFlightReadIds: _withoutId(after.inFlightReadIds, notice.id),
              isNextRequestArmed: false,
              error: null,
            ),
          );
        }
      } on Failure catch (failure) {
        _failedReadId = notice.id;
        _failedMarkAll = false;
        final rolledBack = _current ?? current;
        state = AsyncValue.data(
          rolledBack.copyWith(
            inFlightReadIds: _withoutId(rolledBack.inFlightReadIds, notice.id),
            notices: rolledBack.notices.map((item) {
              if (item.id == notice.id) {
                return item.copyWith(isRead: false);
              }
              return item;
            }).toList(),
            isNextRequestArmed: false,
            error: failure,
          ),
        );
      }
    } else {
      state = AsyncValue.data(base);
    }
  }

  /// Swipe action: flips the read state at once and saves it.
  Future<bool> toggleReadStatus(Notice notice) =>
      setNoticeReadStatus(notice.id, !notice.isRead);

  /// Sets an exact read state at once and saves it.
  ///
  /// The card styling and the unread count update immediately. When the save
  /// fails, the notice goes back to its previous state and the method returns
  /// `false`, so the caller can show a message. Used by the swipe toggle and by
  /// the UNDO action, which must restore the exact previous state.
  Future<bool> setNoticeReadStatus(String id, bool isRead) async {
    final current = _current;
    if (current == null) return false;

    Notice? existing;
    for (final item in current.notices) {
      if (item.id == id) {
        existing = item;
        break;
      }
    }
    if (existing == null) return false;
    if (existing.isRead == isRead) return true;

    final targetRead = isRead;
    final notice = existing;
    state = AsyncValue.data(
      current.copyWith(
        error: null,
        inFlightReadIds: {...current.inFlightReadIds, notice.id},
        notices: current.notices.map((item) {
          if (item.id == notice.id) return item.copyWith(isRead: targetRead);
          return item;
        }).toList(),
      ),
    );

    try {
      if (targetRead) {
        await _repository.markAsRead(notice.id);
      } else {
        await _repository.markAsUnread(notice.id);
      }
      final after = _current;
      if (after != null) {
        state = AsyncValue.data(
          after.copyWith(
            inFlightReadIds: _withoutId(after.inFlightReadIds, notice.id),
            isNextRequestArmed: false,
            error: null,
          ),
        );
      }
      return true;
    } on Failure {
      final rolledBack = _current ?? current;
      state = AsyncValue.data(
        rolledBack.copyWith(
          inFlightReadIds: _withoutId(rolledBack.inFlightReadIds, notice.id),
          notices: rolledBack.notices.map((item) {
            if (item.id == notice.id) return notice;
            return item;
          }).toList(),
          isNextRequestArmed: false,
        ),
      );
      return false;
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
        state = AsyncValue.data(
          after.copyWith(
            isMarkingAllRead: false,
            isNextRequestArmed: false,
            error: null,
          ),
        );
      }
    } on Failure catch (failure) {
      _failedMarkAll = true;
      _failedReadId = null;
      state = AsyncValue.data(
        current.copyWith(
          isMarkingAllRead: false,
          isNextRequestArmed: false,
          notices: snapshot,
          error: failure,
        ),
      );
    }
  }

  /// Runs the failed save again, so the RETRY action actually marks the notice
  /// as read. Returns `false` when the save fails again.
  Future<bool> retryFailedSave() async {
    final current = _current;
    final id = _failedReadId;
    final wasMarkAll = _failedMarkAll;
    _failedReadId = null;
    _failedMarkAll = false;

    if (wasMarkAll) {
      if (current != null) {
        state = AsyncValue.data(current.copyWith(error: null));
      }
      await markAllRead();
      return _current?.error == null;
    }
    if (current == null || id == null) return false;

    // Mark it read again while the save runs, and clear the rollback error.
    state = AsyncValue.data(
      current.copyWith(
        error: null,
        inFlightReadIds: {...current.inFlightReadIds, id},
        notices: current.notices
            .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
            .toList(),
      ),
    );

    try {
      await _repository.markAsRead(id);
      final after = _current;
      if (after != null) {
        state = AsyncValue.data(
          after.copyWith(
            inFlightReadIds: _withoutId(after.inFlightReadIds, id),
            isNextRequestArmed: false,
          ),
        );
      }
      return true;
    } on Failure catch (failure) {
      _failedReadId = id;
      final rolledBack = _current ?? current;
      state = AsyncValue.data(
        rolledBack.copyWith(
          inFlightReadIds: _withoutId(rolledBack.inFlightReadIds, id),
          notices: rolledBack.notices
              .map(
                (item) => item.id == id ? item.copyWith(isRead: false) : item,
              )
              .toList(),
          isNextRequestArmed: false,
          error: failure,
        ),
      );
      return false;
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

  /// Selects one category chip and clears the All/Unread selection so only a
  /// single chip stays highlighted. Tapping the same chip again clears it.
  void selectCategory(String category) {
    final current = _current;
    if (current == null) return;
    final next = current.selectedCategory == category ? null : category;
    state = AsyncValue.data(
      current.copyWith(
        selectedCategory: next,
        filter: NoticeFilter.all,
        error: null,
      ),
    );
  }

  /// Debug switch: arms or disarms one simulated failure.
  ///
  /// While armed, the very next load or save fails once. The flag clears when
  /// that request fails, or when the user taps the switch again.
  void toggleNextFailure() {
    final repository = ref.read(noticeRepositoryProvider);
    final current = _current;
    final isArmed =
        current?.isNextRequestArmed ?? repository.shouldFailNextRequest;
    final next = !isArmed;

    // Set the shared repository/adapter flag first, so the next call fails even
    // if the list is currently in an error state.
    repository.setFailNextRequest(next);

    if (current == null) return;
    state = AsyncValue.data(
      current.copyWith(isNextRequestArmed: next, error: null),
    );
  }
}
