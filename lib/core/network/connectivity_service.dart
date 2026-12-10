import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Watches the device connectivity and checks that the internet is really
/// reachable.
///
/// A Wi-Fi interface can be up while there is no internet, so a plain
/// connectivity listener is not enough. Every event is confirmed with a short
/// DNS probe.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  static const Duration _probeTimeout = Duration(seconds: 3);

  final Connectivity _connectivity;

  /// Emits the current online state first, then every later change.
  Stream<bool> get onStatusChange async* {
    yield await checkNow();
    yield* _connectivity.onConnectivityChanged
        // A platform that has no connectivity plugin must not break the stream.
        .handleError((Object _) {})
        .asyncMap((_) => checkNow())
        .distinct();
  }

  /// Checks the network interfaces and the real reachability right now.
  Future<bool> checkNow() async {
    final List<ConnectivityResult> results;
    try {
      results = await _connectivity.checkConnectivity();
    } on Object {
      // No plugin (tests, unsupported platform): assume the link is up.
      return true;
    }
    final hasInterface = results.any(
      (result) => result != ConnectivityResult.none,
    );
    if (!hasInterface) return false;
    return _probe();
  }

  Future<bool> _probe() async {
    try {
      final addresses = await InternetAddress.lookup('example.com')
          .timeout(_probeTimeout);
      return addresses.isNotEmpty && addresses.first.rawAddress.isNotEmpty;
    } on Object {
      return false;
    }
  }
}
