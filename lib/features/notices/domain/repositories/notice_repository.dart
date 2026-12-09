import '../entities/notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> getNotices({bool unreadOnly = false});
  Future<void> markAsRead(String id);
  Future<int> markAllAsRead();
  void setFailNextRequest(bool value);
  bool get shouldFailNextRequest;
}
