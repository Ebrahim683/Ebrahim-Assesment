import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'connectivity_service.dart';

part 'connectivity_providers.g.dart';

/// One shared connectivity service for the whole app.
@Riverpod(keepAlive: true)
ConnectivityService connectivityService(Ref ref) => ConnectivityService();

/// Emits `true` while the device has a working internet connection.
@riverpod
Stream<bool> isOnlineStream(Ref ref) =>
    ref.watch(connectivityServiceProvider).onStatusChange;
