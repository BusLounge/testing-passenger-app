import 'dart:async';
import 'dart:convert';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class MqttService {
  static final MqttService _instance = MqttService._internal();
  factory MqttService() => _instance;
  MqttService._internal();

  IO.Socket? _socket;
  final StreamController<RouteLocationUpdate> _locationController = StreamController.broadcast();
  final StreamController<ConnectionStatus> _connectionController = StreamController.broadcast();
  final StreamController<SubscriptionStatus> _subscriptionController = StreamController.broadcast();

  // Getters for streams
  Stream<RouteLocationUpdate> get locationStream => _locationController.stream;
  Stream<ConnectionStatus> get connectionStream => _connectionController.stream;
  Stream<SubscriptionStatus> get subscriptionStream => _subscriptionController.stream;

  bool get isConnected => _socket?.connected ?? false;
  Set<String> subscribedRoutes = {};

  Future<void> connect(String serverUrl) async {
    try {
      print('🔌 Connecting to Route-Based WebSocket server: $serverUrl');
      
      _socket = IO.io(serverUrl, 
        IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setExtraHeaders({'Accept': 'application/json'})
          .build()
      );

      // Connection event handlers
      _socket!.onConnect((_) {
        print('✅ Connected to Route-Based WebSocket server');
        _connectionController.add(ConnectionStatus(
          isConnected: true,
          message: 'Connected to server',
          timestamp: DateTime.now(),
        ));
      });

      _socket!.onDisconnect((_) {
        print('❌ Disconnected from Route-Based WebSocket server');
        _connectionController.add(ConnectionStatus(
          isConnected: false,
          message: 'Disconnected from server',
          timestamp: DateTime.now(),
        ));
      });

      // Connection status with available routes
      _socket!.on('connection_status', (data) {
        print('📊 Connection status received: $data');
        _connectionController.add(ConnectionStatus(
          isConnected: true,
          message: 'Server connection established',
          timestamp: DateTime.now(),
          availableRoutes: List<String>.from(data['availableRoutes'] ?? []),
          activeRoutes: List<String>.from(data['activeRoutes'] ?? []),
        ));
      });

      // Route location updates
      _socket!.on('route_location_update', (data) {
        print('📍 Route location update received: $data');
        
        final update = RouteLocationUpdate(
          routeNo: data['routeNo'],
          driverId: data['driverId'],
          driverName: data['driverName'],
          latitude: data['lat']?.toDouble() ?? 0.0,
          longitude: data['lng']?.toDouble() ?? 0.0,
          timestamp: data['timestamp'] ?? DateTime.now().toIso8601String(),
          messageType: data['messageType'] ?? 'location',
          receivedAt: data['receivedAt'] ?? DateTime.now().toIso8601String(),
          speed: data['speed']?.toDouble(),
          heading: data['heading']?.toDouble(),
          accuracy: data['accuracy']?.toDouble(),
        );

        _locationController.add(update);
      });

      // New route available notification
      _socket!.on('new_route_available', (data) {
        print('🆕 New route available: ${data['routeNo']}');
        _connectionController.add(ConnectionStatus(
          isConnected: true,
          message: 'New route ${data['routeNo']} is now available',
          timestamp: DateTime.now(),
          newRoute: data['routeNo'],
        ));
      });

      // Route inactive notification
      _socket!.on('route_inactive', (data) {
        print('🔴 Route inactive: ${data['routeNo']}');
        _connectionController.add(ConnectionStatus(
          isConnected: true,
          message: 'Route ${data['routeNo']} is no longer active',
          timestamp: DateTime.now(),
          inactiveRoute: data['routeNo'],
        ));
      });

      // Route subscription confirmations
      _socket!.on('subscription_confirmed', (data) {
        print('✅ Route subscription confirmed: $data');
        _subscriptionController.add(SubscriptionStatus(
          routeNo: data['routeNo'],
          status: data['status'],
          timestamp: DateTime.now(),
        ));
      });

      // Error handling
      _socket!.onError((error) {
        print('❌ Socket error: $error');
        _connectionController.add(ConnectionStatus(
          isConnected: false,
          message: 'Connection error: $error',
          timestamp: DateTime.now(),
        ));
      });

      // Connect to server
      _socket!.connect();
      
    } catch (e) {
      print('❌ Error connecting to MQTT service: $e');
      _connectionController.add(ConnectionStatus(
        isConnected: false,
        message: 'Connection failed: $e',
        timestamp: DateTime.now(),
      ));
    }
  }

  void subscribeToRoute(String routeNo) {
    if (_socket?.connected == true) {
      print('📱 Subscribing to route: $routeNo');
      _socket!.emit('subscribe_route', {'routeNo': routeNo});
      subscribedRoutes.add(routeNo);
    } else {
      print('❌ Cannot subscribe - not connected to server');
    }
  }

  void unsubscribeFromRoute(String routeNo) {
    if (_socket?.connected == true) {
      print('📱 Unsubscribing from route: $routeNo');
      _socket!.emit('unsubscribe_route', {'routeNo': routeNo});
      subscribedRoutes.remove(routeNo);
    }
  }

  void disconnect() {
    print('🔌 Disconnecting from MQTT service');
    _socket?.disconnect();
    _socket?.dispose();
  }

  void dispose() {
    disconnect();
    _locationController.close();
    _connectionController.close();
    _subscriptionController.close();
  }
}

// Enhanced Data models for Route-Based System
class RouteLocationUpdate {
  final String routeNo;
  final String driverId;
  final String driverName;
  final double latitude;
  final double longitude;
  final String timestamp;
  final String messageType;
  final String receivedAt;
  final double? speed;
  final double? heading;
  final double? accuracy;

  RouteLocationUpdate({
    required this.routeNo,
    required this.driverId,
    required this.driverName,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.messageType,
    required this.receivedAt,
    this.speed,
    this.heading,
    this.accuracy,
  });

  // Create a unique identifier for each driver on a route
  String get uniqueId => '${routeNo}_$driverId';
}

class ConnectionStatus {
  final bool isConnected;
  final String message;
  final DateTime timestamp;
  final List<String>? availableRoutes;
  final List<String>? activeRoutes;
  final String? newRoute;
  final String? inactiveRoute;

  ConnectionStatus({
    required this.isConnected,
    required this.message,
    required this.timestamp,
    this.availableRoutes,
    this.activeRoutes,
    this.newRoute,
    this.inactiveRoute,
  });
}

class SubscriptionStatus {
  final String routeNo;
  final String status;
  final DateTime timestamp;

  SubscriptionStatus({
    required this.routeNo,
    required this.status,
    required this.timestamp,
  });
}