import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../core/errors/exceptions.dart';
import '../../core/utils/logger.dart';
import '../models/route_location_model.dart';
import '../models/connection_status_model.dart';
import '../models/subscription_status_model.dart';

/// Abstract interface for WebSocket data source
abstract class WebSocketDataSource {
  /// Connect to the server
  Future<void> connect(String serverUrl);

  /// Disconnect from the server
  Future<void> disconnect();

  /// Subscribe to a route
  Future<void> subscribeToRoute(String routeNo);

  /// Unsubscribe from a route
  Future<void> unsubscribeFromRoute(String routeNo);

  /// Stream of location updates
  Stream<RouteLocationModel> get locationUpdates;

  /// Stream of connection status updates
  Stream<ConnectionStatusModel> get connectionStatusUpdates;

  /// Stream of subscription status updates
  Stream<SubscriptionStatusModel> get subscriptionStatusUpdates;

  /// Check if connected
  bool get isConnected;

  /// Get subscribed routes
  Set<String> get subscribedRoutes;

  /// Clear all data and close streams
  Future<void> dispose();
}

/// WebSocket data source implementation using socket.io
class WebSocketDataSourceImpl implements WebSocketDataSource {
  io.Socket? _socket;
  final AppLogger _logger;

  // Stream controllers
  final StreamController<RouteLocationModel> _locationController =
      StreamController<RouteLocationModel>.broadcast();
  final StreamController<ConnectionStatusModel> _connectionStatusController =
      StreamController<ConnectionStatusModel>.broadcast();
  final StreamController<SubscriptionStatusModel>
      _subscriptionStatusController =
      StreamController<SubscriptionStatusModel>.broadcast();

  // State management
  bool _isConnected = false;
  final Set<String> _subscribedRoutes = <String>{};

  WebSocketDataSourceImpl(this._logger);

  @override
  Stream<RouteLocationModel> get locationUpdates => _locationController.stream;

  @override
  Stream<ConnectionStatusModel> get connectionStatusUpdates =>
      _connectionStatusController.stream;

  @override
  Stream<SubscriptionStatusModel> get subscriptionStatusUpdates =>
      _subscriptionStatusController.stream;

  @override
  bool get isConnected => _isConnected;

  @override
  Set<String> get subscribedRoutes => Set.unmodifiable(_subscribedRoutes);

  @override
  Future<void> connect(String serverUrl) async {
    try {
      _logger.info('Connecting to WebSocket server: $serverUrl');

      // Disconnect existing connection if any
      if (_socket != null) {
        await disconnect();
      }

      // Create socket connection
      _socket = io.io(serverUrl, <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
      });

      // Set up event listeners
      _setupEventListeners();

      // Connect
      _socket!.connect();
    } catch (e) {
      _logger.error('Failed to connect to WebSocket server', e);
      throw ConnectionException('Failed to connect to server: $e');
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      _logger.info('Disconnecting from WebSocket server');

      _isConnected = false;
      _subscribedRoutes.clear();

      if (_socket != null) {
        _socket!.disconnect();
        _socket!.dispose();
        _socket = null;
      }

      // Emit disconnection status
      _connectionStatusController.add(ConnectionStatusModel(
        isConnected: false,
        message: 'Disconnected from server',
        timestamp: DateTime.now(),
      ));
    } catch (e) {
      _logger.error('Error during disconnection', e);
      throw ConnectionException('Failed to disconnect: $e');
    }
  }

  @override
  Future<void> subscribeToRoute(String routeNo) async {
    try {
      if (!_isConnected) {
        throw ConnectionException('Not connected to server');
      }

      _logger.info('Subscribing to route: $routeNo');

      _socket!.emit('subscribe-route', {'routeNo': routeNo});
      _subscribedRoutes.add(routeNo);

      // Emit subscription status
      _subscriptionStatusController.add(SubscriptionStatusModel(
        routeNo: routeNo,
        status: 'subscribing',
        timestamp: DateTime.now(),
        message: 'Subscribing to route $routeNo',
      ));
    } catch (e) {
      _logger.error('Failed to subscribe to route $routeNo', e);

      _subscriptionStatusController.add(SubscriptionStatusModel(
        routeNo: routeNo,
        status: 'error',
        timestamp: DateTime.now(),
        message: 'Failed to subscribe: $e',
      ));

      throw ServerException('Failed to subscribe to route: $e');
    }
  }

  @override
  Future<void> unsubscribeFromRoute(String routeNo) async {
    try {
      if (!_isConnected) {
        throw ConnectionException('Not connected to server');
      }

      _logger.info('Unsubscribing from route: $routeNo');

      _socket!.emit('unsubscribe-route', {'routeNo': routeNo});
      _subscribedRoutes.remove(routeNo);

      // Emit subscription status
      _subscriptionStatusController.add(SubscriptionStatusModel(
        routeNo: routeNo,
        status: 'unsubscribed',
        timestamp: DateTime.now(),
        message: 'Unsubscribed from route $routeNo',
      ));
    } catch (e) {
      _logger.error('Failed to unsubscribe from route $routeNo', e);
      throw ServerException('Failed to unsubscribe from route: $e');
    }
  }

  /// Set up WebSocket event listeners
  void _setupEventListeners() {
    // Connection events
    _socket!.onConnect((_) {
      _logger.info('Connected to WebSocket server');
      _isConnected = true;

      _connectionStatusController.add(ConnectionStatusModel(
        isConnected: true,
        message: 'Connected to server',
        timestamp: DateTime.now(),
      ));
    });

    _socket!.onDisconnect((_) {
      _logger.info('Disconnected from WebSocket server');
      _isConnected = false;
      _subscribedRoutes.clear();

      _connectionStatusController.add(ConnectionStatusModel(
        isConnected: false,
        message: 'Disconnected from server',
        timestamp: DateTime.now(),
      ));
    });

    _socket!.onConnectError((error) {
      _logger.error('WebSocket connection error', error);
      _isConnected = false;

      _connectionStatusController.add(ConnectionStatusModel(
        isConnected: false,
        message: 'Connection error: $error',
        timestamp: DateTime.now(),
      ));
    });

    _socket!.onError((error) {
      _logger.error('WebSocket error', error);

      _connectionStatusController.add(ConnectionStatusModel(
        isConnected: false,
        message: 'Socket error: $error',
        timestamp: DateTime.now(),
      ));
    });

    // Data events
    _socket!.on('location-update', (data) {
      try {
        final locationData = data as Map<String, dynamic>;
        final locationModel = RouteLocationModel.fromJson(locationData);

        _logger.debug(
            'Received location update for route: ${locationModel.routeNo}');
        _locationController.add(locationModel);
      } catch (e) {
        _logger.error('Failed to parse location update', e);
      }
    });

    _socket!.on('route-subscribed', (data) {
      try {
        final routeData = data as Map<String, dynamic>;
        final routeNo = routeData['routeNo'] as String;

        _logger.info('Successfully subscribed to route: $routeNo');

        _subscriptionStatusController.add(SubscriptionStatusModel(
          routeNo: routeNo,
          status: 'subscribed',
          timestamp: DateTime.now(),
          message: 'Successfully subscribed to route $routeNo',
        ));
      } catch (e) {
        _logger.error('Failed to parse route subscription response', e);
      }
    });

    _socket!.on('route-unsubscribed', (data) {
      try {
        final routeData = data as Map<String, dynamic>;
        final routeNo = routeData['routeNo'] as String;

        _logger.info('Successfully unsubscribed from route: $routeNo');

        _subscriptionStatusController.add(SubscriptionStatusModel(
          routeNo: routeNo,
          status: 'unsubscribed',
          timestamp: DateTime.now(),
          message: 'Successfully unsubscribed from route $routeNo',
        ));
      } catch (e) {
        _logger.error('Failed to parse route unsubscription response', e);
      }
    });

    _socket!.on('subscription-error', (data) {
      try {
        final errorData = data as Map<String, dynamic>;
        final routeNo = errorData['routeNo'] as String;
        final error = errorData['error'] as String;

        _logger.error('Subscription error for route $routeNo: $error');

        _subscriptionStatusController.add(SubscriptionStatusModel(
          routeNo: routeNo,
          status: 'error',
          timestamp: DateTime.now(),
          message: 'Subscription error: $error',
        ));
      } catch (e) {
        _logger.error('Failed to parse subscription error', e);
      }
    });
  }

  @override
  Future<void> dispose() async {
    await disconnect();

    await _locationController.close();
    await _connectionStatusController.close();
    await _subscriptionStatusController.close();

    _logger.info('WebSocket data source disposed');
  }
}
