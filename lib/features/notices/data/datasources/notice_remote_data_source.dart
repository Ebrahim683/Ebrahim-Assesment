import 'package:ebrahim_assesmnent/core/network/api_client.dart';

/// Remote data source for notices.
///
/// Calls [ApiClient] methods (`get`, `post`, etc.) — never Dio directly.
/// Returns raw API payloads; the repository is responsible for mapping them
/// to models and then to pure domain entities.
class NoticeRemoteDataSource {
  final ApiClient _apiClient;

  /// Exposes the underlying client for read-state sync and debug switching.
  ApiClient get apiClient => _apiClient;

  NoticeRemoteDataSource(this._apiClient);

  /// Fetches notices. Pass [unreadOnly] to request `?filter=unread`.
  Future<List<Map<String, dynamic>>> fetchNotices({
    bool unreadOnly = false,
  }) async {
    final response = await _apiClient.get(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return (response.data['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
  }

  /// Marks a single notice as read on the server.
  Future<Map<String, dynamic>> markNoticeAsRead(String id) async {
    final response = await _apiClient.post('/notices/$id/read');
    return response.data as Map<String, dynamic>;
  }

  /// Marks a single notice as unread on the server.
  Future<Map<String, dynamic>> markNoticeAsUnread(String id) async {
    final response = await _apiClient.post('/notices/$id/unread');
    return response.data as Map<String, dynamic>;
  }

  /// Marks all notices as read on the server.
  /// Returns the number of newly-read notices.
  Future<int> markAllNoticesAsRead() async {
    final response = await _apiClient.post('/notices/read-all');
    return (response.data['updated'] as num).toInt();
  }
}
