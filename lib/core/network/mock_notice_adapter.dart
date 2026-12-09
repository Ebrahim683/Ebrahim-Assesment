import 'dart:collection';

import 'package:dio/dio.dart';

/// Mock Dio interceptor that simulates a notices API without a real backend.
///
/// Holds the in-memory read-state and short-circuits requests so no network
/// call is ever made. Used for development and offline-first demonstration.
class MockNoticeAdapter extends Interceptor {
  final List<Map<String, dynamic>> _rawNotices;
  final Set<String> _readIds = {};
  bool _failNextRequest = false;

  /// Creates an adapter seeded with [rawNotices] (parsed from the mock JSON).
  MockNoticeAdapter(this._rawNotices);

  /// Enables/disables the deterministic debug failure switch. When enabled,
  /// the very next GET or POST fails once with a simulated [DioException] and
  /// the flag resets to `false` automatically.
  void setFailNextRequest(bool value) => _failNextRequest = value;

  /// Whether the next request is configured to fail.
  bool get shouldFailNextRequest => _failNextRequest;

  /// Seeds persisted read IDs so server state matches local state on restart.
  void seedReadIds(Iterable<String> ids) => _readIds.addAll(ids);

  /// Read-only view of the read notice IDs currently held in memory.
  Set<String> get readIds => UnmodifiableSetView(_readIds);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_failNextRequest) {
      _failNextRequest = false;
      return handler.reject(
        DioException(
          requestOptions: options,
          error: 'Simulated network error',
          type: DioExceptionType.unknown,
        ),
      );
    }

    final path = options.path;

    if (options.method == 'GET' && path == '/notices') {
      await Future.delayed(const Duration(seconds: 5));
      final unreadOnly = options.queryParameters['filter'] == 'unread';
      final notices = _buildNotices();
      final filtered = unreadOnly
          ? notices.where((n) => n['is_read'] == false).toList()
          : notices;
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {
            'server_time': DateTime.now().toIso8601String(),
            'notices': filtered,
          },
        ),
      );
    }

    final readMatch = RegExp(r'^/notices/(.+)/read$').firstMatch(path);
    if (options.method == 'POST' && readMatch != null) {
      await Future.delayed(const Duration(milliseconds: 400));
      final id = readMatch.group(1)!;
      _readIds.add(id);
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'id': id, 'is_read': true},
        ),
      );
    }

    if (options.method == 'POST' && path == '/notices/read-all') {
      await Future.delayed(const Duration(milliseconds: 400));
      final allIds = _rawNotices.map((n) => n['id'] as String).toSet();
      final before = _readIds.length;
      _readIds.addAll(allIds);
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'updated': _readIds.length - before},
        ),
      );
    }

    return handler.next(options);
  }

  List<Map<String, dynamic>> _buildNotices() {
    return _rawNotices.map((n) {
      final id = n['id'] as String;
      return {
        ...n,
        'is_read': (n['is_read'] as bool?) == true || _readIds.contains(id),
      };
    }).toList();
  }
}
