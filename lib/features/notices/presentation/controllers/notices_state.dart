import 'package:ebrahim_assesmnent/core/errors/failures.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/entities/notice.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notices_state.freezed.dart';

enum NoticeFilter { all, unread }

@freezed
sealed class NoticesState with _$NoticesState {
  const factory NoticesState({
    required List<Notice> notices,
    required NoticeFilter filter,
    required String? selectedCategory,
    required String? expandedNoticeId,
    required Set<String> inFlightReadIds,
    required bool isMarkingAllRead,
    required bool isNextRequestArmed,
    Failure? error,
  }) = _NoticesState;

  const NoticesState._();

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  List<Notice> get visibleNotices {
    var result = notices.where((notice) {
      if (filter == NoticeFilter.unread && notice.isRead) {
        return false;
      }
      return true;
    }).toList();
    if (selectedCategory != null) {
      result = result
          .where((notice) => notice.category == selectedCategory)
          .toList();
    }
    return result;
  }
}
