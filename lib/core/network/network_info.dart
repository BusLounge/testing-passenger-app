import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../utils/logger.dart';

/// Network connectivity checker utility
class NetworkInfo {
  static final NetworkInfo _instance = NetworkInfo._internal();
  factory NetworkInfo() => _instance;
  NetworkInfo._internal();

  final Connectivity _connectivity = Connectivity();

  /// Check if device is connected to internet
  Future<bool> get isConnected async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();

      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }

      // Additional check by trying to reach a known server
      return await _hasInternetAccess();
    } catch (e) {
      logger.error('Error checking connectivity: $e');
      return false;
    }
  }

  /// Get current connectivity type
  Future<ConnectivityResult> get connectivityResult async {
    return await _connectivity.checkConnectivity();
  }

  /// Listen to connectivity changes
  Stream<ConnectivityResult> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged;
  }

  /// Private method to check actual internet access
  Future<bool> _hasInternetAccess() async {
    try {
      final result = await InternetAddress.lookup('google.com').timeout(
        const Duration(seconds: 5),
      );

      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException catch (e) {
      logger.warning('No internet access: $e');
      return false;
    } catch (e) {
      logger.error('Error checking internet access: $e');
      return false;
    }

    return false;
  }

  /// Get connectivity status as human-readable string
  String getConnectivityStatusText(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
        return 'Connected via WiFi';
      case ConnectivityResult.mobile:
        return 'Connected via Mobile Data';
      case ConnectivityResult.ethernet:
        return 'Connected via Ethernet';
      case ConnectivityResult.bluetooth:
        return 'Connected via Bluetooth';
      case ConnectivityResult.vpn:
        return 'Connected via VPN';
      case ConnectivityResult.other:
        return 'Connected via Other';
      case ConnectivityResult.none:
        return 'No Connection';
    }
  }
}
