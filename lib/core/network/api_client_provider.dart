import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// Provides the [ApiClient] implementation.
///
/// Must be overridden in main with the initialized [MockApiClient] instance.
final apiClientProvider = Provider<ApiClient>((ref) {
  throw UnimplementedError(
    'apiClientProvider must be overridden in main with the initialized ApiClient',
  );
});

/// Provides the cached [SharedPreferencesWithCache] instance.
///
/// Must be overridden in main with the initialized instance.
final sharedPreferencesProvider = Provider<SharedPreferencesWithCache>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main with the initialized SharedPreferencesWithCache',
  );
});
