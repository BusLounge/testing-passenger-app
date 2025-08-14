import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../core/errors/exceptions.dart';
import '../../core/utils/logger.dart';
import '../models/connection_status_model.dart';
import '../models/driver_model.dart';
import '../models/route_location_model.dart';
import '../models/route_model.dart';
import '../models/subscription_status_model.dart';

/// Abstract interface for WebSocket data operations
abstract class WebSocketDataSource {
  Future<bool> connect();
  Future<bool> disconnect();
  Future<bool> subscribeToRoute(String routeId);
  Future<bool> unsubscribeFromRoute(String routeId);
  Future<List<DriverModel>> getAvailableDrivers();
  Future<List<RouteModel>> getAvailableRoutes();

  Stream<RouteLocationModel> trackRouteLocation(String routeId);
  Stream<ConnectionStatusModel> getConnectionStatus();
  Stream<SubscriptionStatusModel> getSubscriptionStatus();
}

/// Concrete implementation of WebSocket data source
///
/// Handles real-time communication with the server using Socket.IO
/// for route tracking, location updates, and driver information.
@Injectable(as: WebSocketDataSource)
@singleton
class WebSocketDataSourceImpl implements WebSocketDataSource {
  static const String _defaultServerUrl = 'http://localhost:3000';

  io.Socket? _socket;
  bool _isConnected = false;

  // Stream controllers for real-time data
  final _locationController = StreamController<RouteLocationModel>.broadcast();
  final _connectionController =
      StreamController<ConnectionStatusModel>.broadcast();
  final _subscriptionController =
      StreamController<SubscriptionStatusModel>.broadcast();

  // Connection timeout and retry configuration
  static const Duration _connectionTimeout = Duration(seconds: 10);
  static const Duration _responseTimeout = Duration(seconds: 5);

  @override
  Future<bool> connect() async {
    if (_isConnected && _socket != null) {
      logger.info('WebSocket already connected');
      return true;
    }

    try {
      logger.info('Attempting to connect to WebSocket server...');

      // Configure socket options
      _socket = io.io(_defaultServerUrl, <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
        'timeout': _connectionTimeout.inMilliseconds,
      });

      // Set up event listeners
      _setupEventListeners();

      // Connect with timeout
      final completer = Completer<bool>();
      Timer? timeoutTimer;

      _socket!.on('connect', (_) {
        timeoutTimer?.cancel();
        if (!completer.isCompleted) {
          _isConnected = true;
          logger.info('Successfully connected to WebSocket server');
          _emitConnectionStatus(true);
          completer.complete(true);
        }
      });

      _socket!.on('connect_error', (error) {
        timeoutTimer?.cancel();
        if (!completer.isCompleted) {
          logger.error('WebSocket connection error: $error');
          _emitConnectionStatus(false);
          completer.complete(false);
        }
      });

      // Set connection timeout
      timeoutTimer = Timer(_connectionTimeout, () {
        if (!completer.isCompleted) {
          logger.error('WebSocket connection timeout');
          completer.complete(false);
        }
      });

      // Attempt connection
      _socket!.connect();

      return await completer.future;
    } catch (e) {
      logger.error('Failed to connect to WebSocket: $e');
      _emitConnectionStatus(false);
      return false;
    }
  }

  @override
  Future<bool> disconnect() async {
    try {
      if (_socket != null) {
        _socket!.disconnect();
        _socket!.dispose();
        _socket = null;
      }

      _isConnected = false;
      logger.info('Disconnected from WebSocket server');
      _emitConnectionStatus(false);

      return true;
    } catch (e) {
      logger.error('Error during WebSocket disconnection: $e');
      return false;
    }
  }

  @override
  Future<bool> subscribeToRoute(String routeId) async {
    if (!_isConnected || _socket == null) {
      throw WebSocketException('Not connected to server');
    }

    try {
      logger.info('Subscribing to route: $routeId');

      final completer = Completer<bool>();
      Timer? timeoutTimer;

      // Listen for subscription response
      _socket!.once('route_subscription_response', (data) {
        timeoutTimer?.cancel();
        if (!completer.isCompleted) {
          final success = data['success'] == true;
          final message = data['message'] ?? 'Unknown response';

          if (success) {
            logger.info('Successfully subscribed to route: $routeId');
            _emitSubscriptionStatus(routeId, true, message);
          } else {
            logger.warning('Failed to subscribe to route: $routeId - $message');
            _emitSubscriptionStatus(routeId, false, message);
          }

          completer.complete(success);
        }
      });

      // Set response timeout
      timeoutTimer = Timer(_responseTimeout, () {
        if (!completer.isCompleted) {
          logger.error('Route subscription timeout for: $routeId');
          completer.complete(false);
        }
      });

      // Send subscription request
      _socket!.emit('subscribe_route', {
        'routeId': routeId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return await completer.future;
    } catch (e) {
      logger.error('Error subscribing to route $routeId: $e');
      throw WebSocketException('Failed to subscribe to route: ${e.toString()}');
    }
  }

  @override
  Future<bool> unsubscribeFromRoute(String routeId) async {
    if (!_isConnected || _socket == null) {
      throw WebSocketException('Not connected to server');
    }

    try {
      logger.info('Unsubscribing from route: $routeId');

      final completer = Completer<bool>();
      Timer? timeoutTimer;

      // Listen for unsubscription response
      _socket!.once('route_unsubscription_response', (data) {
        timeoutTimer?.cancel();
        if (!completer.isCompleted) {
          final success = data['success'] == true;
          final message = data['message'] ?? 'Unknown response';

          if (success) {
            logger.info('Successfully unsubscribed from route: $routeId');
            _emitSubscriptionStatus(routeId, false, message);
          } else {
            logger.warning(
                'Failed to unsubscribe from route: $routeId - $message');
          }

          completer.complete(success);
        }
      });

      // Set response timeout
      timeoutTimer = Timer(_responseTimeout, () {
        if (!completer.isCompleted) {
          logger.error('Route unsubscription timeout for: $routeId');
          completer.complete(false);
        }
      });

      // Send unsubscription request
      _socket!.emit('unsubscribe_route', {
        'routeId': routeId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return await completer.future;
    } catch (e) {
      logger.error('Error unsubscribing from route $routeId: $e');
      throw WebSocketException(
          'Failed to unsubscribe from route: ${e.toString()}');
    }
  }

  @override
  Future<List<DriverModel>> getAvailableDrivers() async {
    if (!_isConnected || _socket == null) {
      throw WebSocketException('Not connected to server');
    }

    try {
      logger.debug('Requesting available drivers');

      final completer = Completer<List<DriverModel>>();
      Timer? timeoutTimer;

      // Listen for drivers response
      _socket!.once('drivers_response', (data) {
        timeoutTimer?.cancel();
        if (!completer.isCompleted) {
          try {
            final List<dynamic> driversData = data['drivers'] ?? [];
            final drivers = driversData
                .map((driverData) =>
                    DriverModel.fromJson(driverData as Map<String, dynamic>))
                .toList();

            logger.debug('Received ${drivers.length} available drivers');
            completer.complete(drivers);
          } catch (e) {
            logger.error('Error parsing drivers response: $e');
            completer.completeError(
                WebSocketException('Failed to parse drivers data'));
          }
        }
      });

      // Set response timeout
      timeoutTimer = Timer(_responseTimeout, () {
        if (!completer.isCompleted) {
          logger.error('Drivers request timeout');
          completer
              .completeError(WebSocketException('Drivers request timeout'));
        }
      });

      // Send request for available drivers
      _socket!.emit('get_available_drivers', {
        'timestamp': DateTime.now().toIso8601String(),
      });

      return await completer.future;
    } catch (e) {
      logger.error('Error getting available drivers: $e');
      throw WebSocketException(
          'Failed to get available drivers: ${e.toString()}');
    }
  }

  @override
  Future<List<RouteModel>> getAvailableRoutes() async {
    if (!_isConnected || _socket == null) {
      throw WebSocketException('Not connected to server');
    }

    try {
      logger.debug('Requesting available routes');

      final completer = Completer<List<RouteModel>>();
      Timer? timeoutTimer;

      // Listen for routes response
      _socket!.once('routes_response', (data) {
        timeoutTimer?.cancel();
        if (!completer.isCompleted) {
          try {
            final List<dynamic> routesData = data['routes'] ?? [];
            final routes = routesData
                .map((routeData) =>
                    RouteModel.fromJson(routeData as Map<String, dynamic>))
                .toList();

            logger.debug('Received ${routes.length} available routes');
            completer.complete(routes);
          } catch (e) {
            logger.error('Error parsing routes response: $e');
            completer.completeError(
                WebSocketException('Failed to parse routes data'));
          }
        }
      });

      // Set response timeout
      timeoutTimer = Timer(_responseTimeout, () {
        if (!completer.isCompleted) {
          logger.error('Routes request timeout');
          completer.completeError(WebSocketException('Routes request timeout'));
        }
      });

      // Send request for available routes
      _socket!.emit('get_available_routes', {
        'timestamp': DateTime.now().toIso8601String(),
      });

      return await completer.future;
    } catch (e) {
      logger.error('Error getting available routes: $e');
      throw WebSocketException(
          'Failed to get available routes: ${e.toString()}');
    }
  }

  @override
  Stream<RouteLocationModel> trackRouteLocation(String routeId) {
    return _locationController.stream
        .where((location) => location.routeNo == routeId);
  }

  @override
  Stream<ConnectionStatusModel> getConnectionStatus() {
    return _connectionController.stream;
  }

  @override
  Stream<SubscriptionStatusModel> getSubscriptionStatus() {
    return _subscriptionController.stream;
  }

  /// Set up event listeners for the WebSocket connection
  void _setupEventListeners() {
    if (_socket == null) return;

    // Connection events
    _socket!.on('disconnect', (_) {
      logger.warning('WebSocket disconnected');
      _isConnected = false;
      _emitConnectionStatus(false);
    });

    _socket!.on('reconnect', (_) {
      logger.info('WebSocket reconnected');
      _isConnected = true;
      _emitConnectionStatus(true);
    });

    // Location updates
    _socket!.on('location_update', (data) {
      try {
        final locationModel =
            RouteLocationModel.fromJson(data as Map<String, dynamic>);
        _locationController.add(locationModel);
        logger.debug(
            'Received location update for route: ${locationModel.routeNo}');
      } catch (e) {
        logger.error('Error parsing location update: $e');
      }
    });

    // Error handling
    _socket!.on('error', (error) {
      logger.error('WebSocket error: $error');
      _emitConnectionStatus(false);
    });

    // Server messages
    _socket!.on('message', (data) {
      logger.info('Server message: $data');
    });
  }

  /// Emit connection status update
  void _emitConnectionStatus(bool isConnected) {
    final status = ConnectionStatusModel(
      isConnected: isConnected,
      timestamp: DateTime.now(),
      message: isConnected ? 'Connected to server' : 'Disconnected from server',
    );
    _connectionController.add(status);
  }

  /// Emit subscription status update
  void _emitSubscriptionStatus(
      String routeId, bool isSubscribed, String message) {
    final status = SubscriptionStatusModel(
      routeNo: routeId,
      status: isSubscribed ? 'subscribed' : 'unsubscribed',
      timestamp: DateTime.now(),
      message: message,
    );
    _subscriptionController.add(status);
  }

  /// Clean up resources
  void dispose() {
    _socket?.dispose();
    _locationController.close();
    _connectionController.close();
    _subscriptionController.close();
  }
}
