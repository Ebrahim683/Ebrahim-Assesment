import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Provides the [ApiClient] implementation.
///
/// Uses [MockApiClient] backed by the bundled mock notices asset. The client
/// is created lazily on first read and lives for the lifetime of the
/// [ProviderScope].
final apiClientProvider = AsyncNotifierProvider<ApiClientNotifier, ApiClient>(
  ApiClientNotifier.new,
);

/// Notifier that creates and holds the [MockApiClient] instance.
class ApiClientNotifier extends AsyncNotifier<ApiClient> {
  @override
  Future<ApiClient> build() async {
    return MockApiClient.create();
  }
}
