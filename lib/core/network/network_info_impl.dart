import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';

import '../utils/logger.dart';

/// Abstract interface for network information
abstract class NetworkInfoInterface {
  Future<bool> get isConnected;
  Future<ConnectivityResult> get connectivityResult;
  Stream<ConnectivityResult> get onConnectivityChanged;
}

/// Concrete implementation of network information checker
@Injectable(as: NetworkInfoInterface)
@singleton
class NetworkInfoImpl implements NetworkInfoInterface {
  final Connectivity _connectivity = Connectivity();

  /// Check if device is connected to internet
  @override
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
  @override
  Future<ConnectivityResult> get connectivityResult async {
    return await _connectivity.checkConnectivity();
  }

  /// Listen to connectivity changes
  @override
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
      logger.warning('Network check failed with SocketException: $e');
      return false;
    } catch (e) {
      logger.error('Network check failed with unexpected error: $e');
      return false;
    }

    return false;
  }
}
