import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

import 'mock_notice_adapter.dart';

/// Abstraction over the HTTP client.
///
/// DataSources depend on this abstraction, never on Dio directly.
abstract class ApiClient {
  /// GET request.
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters});

  /// POST request.
  Future<Response> post(String path, {dynamic data});

  /// PUT request.
  Future<Response> put(String path, {dynamic data});

  /// PATCH request.
  Future<Response> patch(String path, {dynamic data});

  /// DELETE request.
  Future<Response> delete(String path);

  /// Seeds locally-persisted read notice IDs into the remote source so the
  /// server returns correct `is_read` flags after a restart.
  void seedReadIds(Iterable<String> ids);

  /// Read-only view of read notice IDs currently held by the remote source.
  Set<String> get readIds;

  /// Deterministic debug switch. When enabled, the very next request fails
  /// once with a simulated error and the flag resets to `false` automatically.
  void setFailNextRequest(bool value);

  /// Whether the next request is configured to fail.
  bool get shouldFailNextRequest;
}

/// Mock implementation of [ApiClient] backed by a bundled JSON asset and a
/// Dio interceptor ([MockNoticeAdapter]). No real network call is made.
class MockApiClient implements ApiClient {
  final Dio _dio;
  final MockNoticeAdapter _adapter;

  MockApiClient._internal(this._dio, this._adapter);

  @override
  void seedReadIds(Iterable<String> ids) => _adapter.seedReadIds(ids);

  @override
  Set<String> get readIds => _adapter.readIds;

  @override
  void setFailNextRequest(bool value) => _adapter.setFailNextRequest(value);

  @override
  bool get shouldFailNextRequest => _adapter.shouldFailNextRequest;

  /// Creates a [MockApiClient] that loads notices from `assets/mock/notices.json`.
  static Future<MockApiClient> create() async {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://school.api.example',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    final jsonString = await rootBundle.loadString('assets/mock/notices.json');
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    final List<dynamic> rawList = json['notices'] as List<dynamic>;
    final adapter = MockNoticeAdapter(rawList.cast<Map<String, dynamic>>());
    dio.interceptors.add(adapter);

    return MockApiClient._internal(dio, adapter);
  }

  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.get(path, queryParameters: queryParameters);
  }

  @override
  Future<Response> post(String path, {dynamic data}) async {
    return _dio.post(path, data: data);
  }

  @override
  Future<Response> put(String path, {dynamic data}) async {
    return _dio.put(path, data: data);
  }

  @override
  Future<Response> patch(String path, {dynamic data}) async {
    return _dio.patch(path, data: data);
  }

  @override
  Future<Response> delete(String path) async {
    return _dio.delete(path);
  }
}
