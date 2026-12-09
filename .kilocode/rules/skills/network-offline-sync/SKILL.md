---
name: network-offline-sync
description: Triggers whenever tasks involve HTTP networking, Dio client, Interceptors, Token Refresh, Error Mapping, or selective Feature-Level Offline Caching (Drift SQLite) with two-way Data Mappers.
globs: "lib/core/network/**,lib/core/database/**,lib/features/**/data/**"
---

# Network Architecture, Selective Offline Sync & Two-Way Data Mappers

This skill governs HTTP networking (Dio), Interceptors, and selective local data persistence (Drift). It enforces Clean Architecture boundaries by mandating two-way Data Mappers so that database rows are never leaked to the domain/UI layers, and domain entities are cleanly converted into database companions.

---

## 1. Feature-Level Caching Decision Matrix (CRITICAL)

Even when Drift SQLite is present in the project, **NEVER assume every feature needs offline caching**. Evaluate each feature using this matrix:

```text
How to determine if [Feature] needs Offline Caching (Drift):

1. Explicit User Prompt:
   - "enable offline cache / store locally" ────────> ENABLE CACHING (Pattern B)
   - "realtime / no cache / direct api only" ───────> DISABLE CACHING (Pattern A)

2. Business Nature (When not explicitly specified):
   - Cache Candidates: Chat messages, user feed, saved items, profile info.
   - Non-Cache Candidates: Payment processing, checkout, live stock/crypto tickers, OTP verification, search autocomplete.
```

### Architectural Divergence per Feature:

| Feature Requirement           | Data Layer Structure                                                                                             | Data Flow Pipeline                                                                         |
| :---------------------------- | :--------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------- |
| **NO Caching (Direct API)**   | `datasources/remote_data_source.dart` ONLY                                                                       | `API -> RemoteDataSource -> Repository -> Controller -> UI`                                |
| **WITH Caching (Drift SSOT)** | `datasources/remote_data_source.dart`<br>`datasources/local_data_source.dart`<br>`mappers/[feature]_mapper.dart` | `API -> Drift Local DB (Upsert) -> Reactive Stream (Mapped to Entity) -> Controller -> UI` |

---

## 2. Clean Architecture Isolation: Two-Way Data Mapper

**Strict Separation Rule:**

- **Drift Generated Classes** (`MessagesTableData`, `MessagesTableCompanion`) belong EXCLUSIVELY to the `data` layer.
- **Domain Entities** (`Message`) belong EXCLUSIVELY to the `domain` layer.
- Presentation and UI layers must NEVER import or reference Drift classes directly.

A dedicated Mapper extension or class converts between Drift records, companions, and pure domain entities:

```dart
// lib/features/chat/data/mappers/message_mapper.dart
import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/message.dart';

extension MessageTableDataToEntity on MessagesTableData {
  /// Converts Drift SQLite row into a pure, immutable Domain Entity for UI consumption
  Message toEntity() {
    return Message(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      content: textContent,
      createdAt: createdAt,
      status: MessageDeliveryStatus.values.firstWhere(
        (e) => e.name == deliveryStatus,
        orElse: () => MessageDeliveryStatus.sent,
      ),
    );
  }
}

extension MessageEntityToCompanion on Message {
  /// Converts a Domain Entity into a Drift Companion for DB insert/update operations
  MessagesTableCompanion toCompanion() {
    return MessagesTableCompanion.insert(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      textContent: content,
      createdAt: createdAt,
      deliveryStatus: Value(status.name),
    );
  }
}

extension MessageRemoteModelToCompanion on Map<String, dynamic> {
  /// Converts raw REST/Socket JSON payload into Drift Companion for conflict updates
  MessagesTableCompanion toMessageCompanion() {
    return MessagesTableCompanion.insert(
      id: this['id'] as String,
      conversationId: this['conversation_id'] as String,
      senderId: this['sender_id'] as String,
      textContent: this['content'] as String,
      createdAt: DateTime.parse(this['created_at'] as String),
      deliveryStatus: Value(this['delivery_status'] as String? ?? 'sent'),
    );
  }
}
```

---

## 3. Universal Network Client Contract & Dio Implementation

The application must not couple data sources directly with raw package implementations.

```dart
// lib/core/network/api_client.dart
import 'package:dio/dio.dart';

abstract interface class ApiClient {
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  });

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  });

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  });

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  });
}
```

```dart
// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';
import 'api_client.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

class DioClient implements ApiClient {
  final Dio _dio;

  DioClient({
    required String baseUrl,
    required AuthInterceptor authInterceptor,
    required ErrorInterceptor errorInterceptor,
    required LoggingInterceptor loggingInterceptor,
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          ),
        )..interceptors.addAll([
            authInterceptor,
            errorInterceptor,
            loggingInterceptor,
          ]);

  @override
  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? queryParameters, Options? options}) {
    return _dio.get<T>(path, queryParameters: queryParameters, options: options);
  }

  @override
  Future<Response<T>> post<T>(String path, {dynamic data, Map<String, dynamic>? queryParameters, Options? options}) {
    return _dio.post<T>(path, data: data, queryParameters: queryParameters, options: options);
  }

  @override
  Future<Response<T>> put<T>(String path, {dynamic data, Map<String, dynamic>? queryParameters, Options? options}) {
    return _dio.put<T>(path, data: data, queryParameters: queryParameters, options: options);
  }

  @override
  Future<Response<T>> delete<T>(String path, {dynamic data, Map<String, dynamic>? queryParameters, Options? options}) {
    return _dio.delete<T>(path, data: data, queryParameters: queryParameters, options: options);
  }
}
```

---

## 4. Centralized Interceptors Pipeline

### A. Auth & Token Refresh Interceptor (`QueuedInterceptor`)

Locks the queue during 401 token refresh to prevent concurrent refresh loops and retries pending requests.

```dart
// lib/core/network/interceptors/auth_interceptor.dart
import 'package:dio/dio.dart';
import '../../storage/secure_storage_service.dart';

class AuthInterceptor extends QueuedInterceptor {
  final SecureStorageService _storage;
  final Dio _tokenDio; // Dedicated raw Dio without interceptors

  AuthInterceptor(this._storage, this._tokenDio);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) {
        return handler.next(err);
      }

      try {
        final refreshResponse = await _tokenDio.post(
          '/auth/refresh-token',
          data: {'refresh_token': refreshToken},
        );

        final newAccessToken = refreshResponse.data['access_token'] as String;
        final newRefreshToken = refreshResponse.data['refresh_token'] as String?;

        await _storage.saveAccessToken(newAccessToken);
        if (newRefreshToken != null) {
          await _storage.saveRefreshToken(newRefreshToken);
        }

        final options = err.requestOptions;
        options.headers['Authorization'] = 'Bearer $newAccessToken';

        final retryResponse = await _tokenDio.fetch(options);
        return handler.resolve(retryResponse);
      } catch (e) {
        await _storage.clearTokens();
        return handler.next(err);
      }
    }
    handler.next(err);
  }
}
```

### B. Typed Error Interceptor

Transforms raw `DioException` instances into domain-level typed failures.

```dart
// lib/core/network/interceptors/error_interceptor.dart
import 'package:dio/dio.dart';
import '../../errors/failures.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        const Failure.network(),
      DioExceptionType.badResponse => () {
          final statusCode = err.response?.statusCode ?? 500;
          final dynamic data = err.response?.data;
          final msg = (data is Map<String, dynamic> ? data['message'] : null) ?? 'Server error occurred.';
          if (statusCode == 401) return Failure.unauthorized(message: msg.toString());
          return Failure.server(statusCode: statusCode, message: msg.toString());
        }(),
      _ => Failure.unknown(message: err.message ?? 'Unexpected error occurred.'),
    };

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: failure,
        response: err.response,
        type: err.type,
      ),
    );
  }
}
```

---

## 5. Pattern A: Direct API Feature (No Offline Caching)

Used for transactional, realtime, or non-cached features:

```dart
// lib/features/checkout/data/repositories/checkout_repository_impl.dart
import '../../domain/entities/payment_result.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/checkout_remote_data_source.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  final CheckoutRemoteDataSource _remoteDataSource;

  CheckoutRepositoryImpl(this._remoteDataSource);

  @override
  Future<PaymentResult> processPayment(Map<String, dynamic> payload) async {
    final model = await _remoteDataSource.submitPayment(payload);
    return model.toEntity();
  }
}
```

---

## 6. Pattern B: Offline-First Drift Feature with Indexed Tables & SSOT

Used for cached features (e.g., chat messages, user profile, items feed):

### A. Drift Schema with Indexing

```dart
// lib/core/database/tables/messages_table.dart
import 'package:drift/drift.dart';

@TableIndex(name: 'msg_conversation_created_idx', columns: {#conversationId, #createdAt})
class MessagesTable extends Table {
  TextColumn get id => text()(); // Remote Server ID (Primary Key)
  TextColumn get conversationId => text()();
  TextColumn get senderId => text()();
  TextColumn get textContent => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get deliveryStatus => text().withDefault(const Constant('sent'))();

  @override
  Set<Column> get primaryKey => {id};
}
```

### B. Message DAO

```dart
// lib/core/database/daos/message_dao.dart
import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/messages_table.dart';

part 'message_dao.g.dart';

@DriftAccessor(tables: [MessagesTable])
class MessageDao extends DatabaseAccessor<AppDatabase> with _$MessageDaoMixin {
  MessageDao(super.db);

  Stream<List<MessagesTableData>> watchMessages(String conversationId) {
    return (select(messagesTable)
          ..where((tbl) => tbl.conversationId.equals(conversationId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .watch();
  }

  Future<void> upsertMessages(List<MessagesTableCompanion> messages) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(messagesTable, messages);
    });
  }

  Future<void> insertSingleMessage(MessagesTableCompanion message) async {
    await into(messagesTable).insertOnConflictUpdate(message);
  }
}
```

### C. Offline-First Repository using the Two-Way Mapper

```dart
// lib/features/chat/data/repositories/chat_repository_impl.dart
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../../../../core/database/daos/message_dao.dart';
import '../mappers/message_mapper.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remoteDataSource;
  final MessageDao _messageDao;

  ChatRepositoryImpl(this._remoteDataSource, this._messageDao);

  @override
  Stream<List<Message>> watchMessages(String conversationId) {
    // Converts SQLite rows into pure Domain Entities via Mapper
    return _messageDao
        .watchMessages(conversationId)
        .map((rows) => rows.map((row) => row.toEntity()).toList());
  }

  @override
  Future<void> syncMessages(String conversationId) async {
    // 1. Fetch remote raw models
    final remoteData = await _remoteDataSource.fetchMessages(conversationId);

    // 2. Convert to Drift companions via Mapper and upsert
    final companions = remoteData.map((json) => json.toMessageCompanion()).toList();
    await _messageDao.upsertMessages(companions);
  }

  @override
  Future<void> sendMessage(Message message) async {
    // Convert pure domain entity to DB companion via Mapper
    await _messageDao.insertSingleMessage(message.toCompanion());
  }
}
```

---

## 7. Auto-Reconnecting WebSocket Client

Writes directly to Drift SQLite companion format using the mapper logic.

```dart
// lib/core/network/socket_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../database/daos/message_dao.dart';
import '../database/app_database.dart';

class SocketService {
  final MessageDao _messageDao;
  final String _wsUrl;

  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  bool _isConnected = false;
  int _reconnectAttempts = 0;

  SocketService(this._messageDao, this._wsUrl);

  bool get isConnected => _isConnected;

  void connect() {
    if (_isConnected) return;

    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      _isConnected = true;
      _reconnectAttempts = 0;
      _reconnectTimer?.cancel();

      _channel!.stream.listen(
        (rawData) => _handleIncomingData(rawData),
        onDone: () => _scheduleReconnect(),
        onError: (err) {
          if (kDebugMode) debugPrint('[SOCKET ERROR] => $err');
          _scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[SOCKET CONNECTION FAILED] => $e');
      _scheduleReconnect();
    }
  }

  Future<void> _handleIncomingData(dynamic rawData) async {
    try {
      final Map<String, dynamic> json = jsonDecode(rawData as String);

      final companion = MessagesTableCompanion.insert(
        id: json['id'] as String,
        conversationId: json['conversation_id'] as String,
        senderId: json['sender_id'] as String,
        textContent: json['content'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        deliveryStatus: const Value('delivered'),
      );

      await _messageDao.insertSingleMessage(companion);
    } catch (parseError) {
      if (kDebugMode) debugPrint('[SOCKET PARSE ERROR] => $parseError');
    }
  }

  void _scheduleReconnect() {
    _isConnected = false;
    _channel?.sink.close();
    _channel = null;

    _reconnectTimer?.cancel();
    final delaySeconds = (_reconnectAttempts < 6) ? (1 << _reconnectAttempts) : 30;
    _reconnectAttempts++;

    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!_isConnected) connect();
    });
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
    _isConnected = false;
    _reconnectAttempts = 0;
  }
}
```
