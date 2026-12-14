import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/network/network_info.dart';

/// Publishes distinct internet status changes. Native connections also check
/// HTTPS reachability, and browser builds use the available transport signal.
class InternetMonitor {
  InternetMonitor(this._network, this._client);

  final NetworkInfoI _network;
  final Dio _client;

  Future<bool> _hasInternet(CancelToken token) async {
    const endpoints = [
      'https://connectivitycheck.gstatic.com/generate_204',
      'https://api.audius.co/v1/tracks/search',
      'https://feeds.npr.org/510351/podcast.xml',
    ];
    final result = Completer<bool>();
    var remaining = endpoints.length;
    for (final endpoint in endpoints) {
      unawaited(() async {
        var reachable = false;
        try {
          final response = await _client.head<void>(
            endpoint,
            cancelToken: token,
            options: Options(
              followRedirects: false,
              receiveTimeout: const Duration(seconds: 4),
              validateStatus: (status) => status != null,
            ),
          );
          final status = response.statusCode!;
          reachable = endpoint == endpoints.first
              ? status == 204
              : status >= 200 &&
                    status < 500 &&
                    (status < 300 || status >= 400);
        } catch (_) {
          // A different endpoint can still confirm internet access.
        }
        remaining--;
        if (!result.isCompleted && (reachable || remaining == 0)) {
          result.complete(reachable);
        }
      }());
    }
    return result.future;
  }

  /// Begins probing on subscription and releases the timer and requests on cancel.
  Stream<bool> get online => Stream.multi((sink) {
    var generation = 0;
    bool? previous;
    var active = true;
    CancelToken? request;

    Future<void> check() async {
      final checkId = ++generation;
      request?.cancel();
      request = null;
      bool reachable;
      try {
        reachable = await _network.isConnected();
        if (reachable && !kIsWeb && active && checkId == generation) {
          final token = request = CancelToken();
          reachable = await _hasInternet(token);
        }
      } catch (_) {
        reachable = false;
      }
      if (!active || checkId != generation || reachable == previous) return;
      previous = reachable;
      sink.add(reachable);
    }

    final subscription = _network.onConnectivityChanged.listen(
      (_) => unawaited(check()),
      onError: (Object error, StackTrace stack) => unawaited(check()),
    );
    final timer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => unawaited(check()),
    );
    unawaited(check());
    sink.onCancel = () async {
      active = false;
      timer.cancel();
      request?.cancel();
      await subscription.cancel();
    };
  });
}
