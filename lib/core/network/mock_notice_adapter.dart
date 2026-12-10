import 'dart:collection';

import 'package:dio/dio.dart';

/// Mock Dio interceptor that simulates a notices API without a real backend.
///
/// Holds the in-memory read-state and short-circuits requests so no network
/// call is ever made. Used for development and offline-first demonstration.
class MockNoticeAdapter extends Interceptor {
  final List<Map<String, dynamic>> _rawNotices;
  final Set<String> _readIds = {};
  final Set<String> _unreadIds = {};
  bool _failNextRequest = false;

  /// Creates an adapter seeded with [rawNotices] (parsed from the mock JSON).
  MockNoticeAdapter(this._rawNotices);

  /// Enables/disables the deterministic debug failure switch. When enabled,
  /// the very next GET or POST fails once with a simulated [DioException] and
  /// the flag resets to `false` automatically.
  void setFailNextRequest(bool value) => _failNextRequest = value;

  /// Arms one simulated failure. The next request throws once and clears it.
  void triggerNextFailure() => _failNextRequest = true;

  /// Whether the next request is configured to fail.
  bool get shouldFailNextRequest => _failNextRequest;

  /// Seeds persisted read IDs so server state matches local state on restart.
  void seedReadIds(Iterable<String> ids) => _readIds.addAll(ids);

  /// Seeds persisted unread overrides, so notices that start out read in the
  /// fixture stay unread after a restart.
  void seedUnreadIds(Iterable<String> ids) => _unreadIds.addAll(ids);

  /// Restores the original read states from the bundled fixture.
  void resetReadStates() {
    _readIds.clear();
    _unreadIds.clear();
    _failNextRequest = false;
  }

  /// Read-only view of the read notice IDs currently held in memory.
  Set<String> get readIds => UnmodifiableSetView(_readIds);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    final isGetNotices = options.method == 'GET' && path == '/notices';
    final readMatch = RegExp(r'^/notices/(.+)/read$').firstMatch(path);
    final isMarkRead = options.method == 'POST' && readMatch != null;
    final unreadMatch = RegExp(r'^/notices/(.+)/unread$').firstMatch(path);
    final isMarkUnread = options.method == 'POST' && unreadMatch != null;
    final isMarkAllRead =
        options.method == 'POST' && path == '/notices/read-all';

    if (!isGetNotices && !isMarkRead && !isMarkUnread && !isMarkAllRead) {
      return handler.next(options);
    }

    // Simulated latency first, so the failure lands like a real network error.
    // The notices fetch is slow on purpose, to show the skeleton shimmer.
    await Future.delayed(Duration(milliseconds: isGetNotices ? 5000 : 400));

    // One-shot deterministic failure: fires once, then clears itself.
    if (_failNextRequest) {
      _failNextRequest = false;
      return handler.reject(
        DioException(
          requestOptions: options,
          response: Response(
            requestOptions: options,
            statusCode: 500,
            data: {'message': 'Simulated server error'},
          ),
          error: 'Simulated server error',
          type: DioExceptionType.badResponse,
        ),
      );
    }

    if (isGetNotices) {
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

    if (isMarkRead) {
      final id = readMatch.group(1)!;
      _readIds.add(id);
      _unreadIds.remove(id);
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'id': id, 'is_read': true},
        ),
      );
    }

    if (isMarkUnread) {
      final id = unreadMatch.group(1)!;
      _readIds.remove(id);
      _unreadIds.add(id);
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'id': id, 'is_read': false},
        ),
      );
    }

    if (isMarkAllRead) {
      final allIds = _rawNotices.map((n) => n['id'] as String).toSet();
      final before = _readIds.length;
      _readIds.addAll(allIds);
      _unreadIds.clear();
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
    final shiftedDates = _recentDates();
    return _rawNotices.map((n) {
      final id = n['id'] as String;
      return {
        ...n,
        if (shiftedDates[id] != null)
          'published_at': shiftedDates[id]!.toIso8601String(),
        'is_read': _unreadIds.contains(id)
            ? false
            : (n['is_read'] as bool?) == true || _readIds.contains(id),
      };
    }).toList();
  }

  /// Re-anchors the fixture's publication times onto the last few days.
  ///
  /// The bundled JSON uses fixed dates, so without this the UI would show
  /// labels like "730 days ago". The original gaps are scaled onto the last
  /// three days so the newest notice reads "just now" style and older ones
  /// fall to "Yesterday" or a weekday.
  Map<String, DateTime> _recentDates() {
    final parsed = <String, DateTime>{};
    for (final notice in _rawNotices) {
      final raw = notice['published_at'] as String?;
      final date = raw == null ? null : DateTime.tryParse(raw);
      final id = notice['id'] as String?;
      if (date != null && id != null) {
        parsed[id] = date;
      }
    }
    if (parsed.isEmpty) return const {};

    final dates = parsed.values.toList();
    final newest = dates.reduce((a, b) => a.isAfter(b) ? a : b);
    final oldest = dates.reduce((a, b) => a.isBefore(b) ? a : b);
    final spanMinutes = newest.difference(oldest).inMinutes;

    const freshAge = Duration(minutes: 25);
    const maxAge = Duration(days: 3);
    final scale = spanMinutes == 0
        ? 0.0
        : (maxAge.inMinutes - freshAge.inMinutes) / spanMinutes;

    final now = DateTime.now();
    return parsed.map((id, date) {
      final age = Duration(
        minutes:
            freshAge.inMinutes +
            (newest.difference(date).inMinutes * scale).round(),
      );
      return MapEntry(id, now.subtract(age));
    });
  }
}
