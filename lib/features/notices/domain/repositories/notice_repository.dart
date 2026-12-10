import '../entities/notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> getNotices({bool unreadOnly = false});
  Future<void> markAsRead(String id);
  Future<void> markAsUnread(String id);
  Future<int> markAllAsRead();

  /// Clears the saved read IDs and the mock read state, so every notice goes
  /// back to its initial `is_read` value.
  Future<void> resetReadStates();

  /// Arms or disarms one simulated failure for the very next network call.
  void setFailNextRequest(bool value);

  /// Whether the next network call is set to fail once.
  bool get shouldFailNextRequest;

  /// Arms a single simulated failure for the very next network call.
  void triggerNextFailure();
}
