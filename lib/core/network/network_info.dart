import 'package:connectivity_plus/connectivity_plus.dart';

/// Reports available network transports.
abstract class NetworkInfoI {
  Future<bool> isConnected();

  Future<List<ConnectivityResult>> get connectivityResult;

  Stream<List<ConnectivityResult>> get onConnectivityChanged;
}

/// Adapts the platform connectivity plugin for consumers that need transport events.
class NetworkInfo implements NetworkInfoI {
  Connectivity connectivity;

  static final _networkInfo = NetworkInfo._internal(Connectivity());

  factory NetworkInfo() => _networkInfo;

  NetworkInfo._internal(this.connectivity);

  /// Reports whether a transport is available. It does not check internet reachability.
  @override
  Future<bool> isConnected() async => (await connectivityResult).any(
    (result) => result != ConnectivityResult.none,
  );

  @override
  Future<List<ConnectivityResult>> get connectivityResult =>
      connectivity.checkConnectivity();

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      connectivity.onConnectivityChanged;
}
