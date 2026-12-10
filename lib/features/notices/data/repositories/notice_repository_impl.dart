import 'package:ebrahim_assesmnent/core/errors/failures.dart';
import 'package:ebrahim_assesmnent/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:ebrahim_assesmnent/features/notices/data/models/notice_model.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/entities/notice.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/repositories/notice_repository.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository implementation backed by the remote data source and local
/// persistence.
///
/// Read notice IDs are persisted in [SharedPreferencesWithCache] so read flags
/// survive app restarts. Dio errors are mapped to typed [Failure] instances.
class NoticeRepositoryImpl implements NoticeRepository {
  static const _readIdsKey = 'read_notice_ids';
  static const _unreadIdsKey = 'unread_notice_ids';

  final NoticeRemoteDataSource _remoteDataSource;
  final SharedPreferencesWithCache _prefs;

  NoticeRepositoryImpl(this._remoteDataSource, this._prefs);

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async {
    try {
      // Sync server read-state with locally persisted read IDs.
      final persisted = _prefs.getStringList(_readIdsKey) ?? <String>[];
      final persistedUnread = _prefs.getStringList(_unreadIdsKey) ?? <String>[];
      _remoteDataSource.apiClient.seedReadIds(persisted);
      _remoteDataSource.apiClient.seedUnreadIds(persistedUnread);

      final raw = await _remoteDataSource.fetchNotices(unreadOnly: unreadOnly);
      final readIds = <String>{};
      final unreadIds = <String>{};
      final notices = <Notice>[];
      for (final item in raw) {
        final model = NoticeModel.fromJson(item);
        final id = model.id ?? '';
        if (model.isRead == true) {
          readIds.add(id);
        } else if (persistedUnread.contains(id)) {
          unreadIds.add(id);
        }
        notices.add(model.toEntity());
      }
      await _prefs.setStringList(_readIdsKey, readIds.toList());
      await _prefs.setStringList(_unreadIdsKey, unreadIds.toList());

      if (unreadOnly) {
        return notices.where((n) => !n.isRead).toList();
      }
      return notices;
    } on DioException catch (e) {
      throw _toFailure(e);
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      await _remoteDataSource.markNoticeAsRead(id);
      final persisted = _prefs.getStringList(_readIdsKey) ?? <String>[];
      if (!persisted.contains(id)) {
        persisted.add(id);
        await _prefs.setStringList(_readIdsKey, persisted);
      }
      final unread = _prefs.getStringList(_unreadIdsKey) ?? <String>[];
      if (unread.remove(id)) {
        await _prefs.setStringList(_unreadIdsKey, unread);
      }
      _remoteDataSource.apiClient.seedReadIds([id]);
    } on DioException catch (e) {
      throw _toFailure(e);
    }
  }

  @override
  Future<void> markAsUnread(String id) async {
    try {
      await _remoteDataSource.markNoticeAsUnread(id);
      final unread = _prefs.getStringList(_unreadIdsKey) ?? <String>[];
      if (!unread.contains(id)) {
        unread.add(id);
        await _prefs.setStringList(_unreadIdsKey, unread);
      }
      final read = _prefs.getStringList(_readIdsKey) ?? <String>[];
      if (read.remove(id)) {
        await _prefs.setStringList(_readIdsKey, read);
      }
    } on DioException catch (e) {
      throw _toFailure(e);
    }
  }

  @override
  Future<int> markAllAsRead() async {
    try {
      final count = await _remoteDataSource.markAllNoticesAsRead();
      await _prefs.setStringList(
        _readIdsKey,
        _remoteDataSource.apiClient.readIds.toList(),
      );
      await _prefs.remove(_unreadIdsKey);
      return count;
    } on DioException catch (e) {
      throw _toFailure(e);
    }
  }

  @override
  Future<void> resetReadStates() async {
    await _prefs.remove(_readIdsKey);
    await _prefs.remove(_unreadIdsKey);
    _remoteDataSource.apiClient.resetReadStates();
  }

  @override
  void setFailNextRequest(bool value) {
    _remoteDataSource.apiClient.setFailNextRequest(value);
  }

  @override
  void triggerNextFailure() {
    _remoteDataSource.apiClient.setFailNextRequest(true);
  }

  @override
  bool get shouldFailNextRequest =>
      _remoteDataSource.apiClient.shouldFailNextRequest;

  Failure _toFailure(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Failure.network(e.message);
      case DioExceptionType.badResponse:
        return Failure.server(e.message);
      case DioExceptionType.cancel:
        return Failure.unknown(e.message);
      case DioExceptionType.unknown:
      default:
        return Failure.unknown(e.message);
    }
  }
}
