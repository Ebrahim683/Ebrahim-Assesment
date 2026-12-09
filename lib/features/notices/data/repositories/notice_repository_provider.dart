import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ebrahim_assesmnent/core/network/api_client.dart';
import 'package:ebrahim_assesmnent/core/network/api_client_provider.dart';
import 'package:ebrahim_assesmnent/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:ebrahim_assesmnent/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:ebrahim_assesmnent/features/notices/domain/repositories/notice_repository.dart';

/// Provides the [NoticeRepository] implementation.
///
/// Wires the [ApiClient] and local [SharedPreferencesWithCache] into the
/// [NoticeRepositoryImpl]. Must be overridden in main with initialized values.
final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return NoticeRepositoryImpl(NoticeRemoteDataSource(apiClient), prefs);
});
