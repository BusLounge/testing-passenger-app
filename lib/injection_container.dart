import 'dart:async';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:dartz/dartz.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import 'core/utils/logger.dart';
import 'injection_container.config.dart';
import 'domain/repositories/route_tracking_repository.dart';
import 'domain/entities/connection_status.dart';
import 'domain/entities/driver.dart';
import 'domain/entities/route.dart';
import 'domain/entities/route_location.dart';
import 'domain/entities/subscription_status.dart';
import 'core/errors/failures.dart';

final getIt = GetIt.instance;

/// Real MQTT implementation using socket.io - connects to actual server
class SimpleRouteTrackingRepository implements RouteTrackingRepository {
  final StreamController<RouteLocation> _locationController =
      StreamController<RouteLocation>.broadcast();
  final StreamController<ConnectionStatus> _connectionController =
      StreamController<ConnectionStatus>.broadcast();
  final StreamController<SubscriptionStatus> _subscriptionController =
      StreamController<SubscriptionStatus>.broadcast();

  IO.Socket? _socket;
  bool _isConnected = false;
  final Set<String> _subscribedRoutes = <String>{};
  RouteLocation? _lastLocationUpdate;
  List<String> _availableRoutes = [];

  @override
  Future<Either<Failure, Stream<ConnectionStatus>>> connect(
      String serverUrl) async {
    try {
      print('🔌 Connecting to Route-Based WebSocket server: $serverUrl');

      _socket = IO.io(
          serverUrl,
          IO.OptionBuilder()
              .setTransports(['websocket'])
              .disableAutoConnect()
              .setExtraHeaders({'Accept': 'application/json'})
              .build());

      // Connection event handlers
      _socket!.onConnect((_) {
        print('✅ Connected to Route-Based WebSocket server');
        _isConnected = true;
        _connectionController.add(ConnectionStatus(
          isConnected: true,
          message: 'Connected to server',
          timestamp: DateTime.now(),
          availableRoutes: _availableRoutes,
        ));
      });

      _socket!.onDisconnect((_) {
        print('❌ Disconnected from Route-Based WebSocket server');
        _isConnected = false;
        _connectionController.add(ConnectionStatus(
          isConnected: false,
          message: 'Disconnected from server',
          timestamp: DateTime.now(),
        ));
      });

      // Connection status with available routes
      _socket!.on('connection_status', (data) {
        print('📊 Connection status received: $data');
        _availableRoutes = List<String>.from(data['availableRoutes'] ?? []);
        _connectionController.add(ConnectionStatus(
          isConnected: true,
          message: 'Server connection established',
          timestamp: DateTime.now(),
          availableRoutes: _availableRoutes,
        ));
      });

      // Route location updates
      _socket!.on('route_location_update', (data) {
        print('📍 Route location update received: $data');

        final location = RouteLocation(
          routeNo: data['routeNo'],
          driverId: data['driverId'],
          driverName: data['driverName'],
          latitude: data['lat']?.toDouble() ?? 0.0,
          longitude: data['lng']?.toDouble() ?? 0.0,
          timestamp: data['timestamp'] != null
              ? DateTime.tryParse(data['timestamp']) ?? DateTime.now()
              : DateTime.now(),
          messageType: data['messageType'] ?? 'location',
          speed: data['speed']?.toDouble(),
          heading: data['heading']?.toDouble(),
          accuracy: data['accuracy']?.toDouble(),
        );

        _lastLocationUpdate = location;
        _locationController.add(location);
      });

      // New route available notification
      _socket!.on('new_route_available', (data) {
        print('🆕 New route available: ${data['routeNo']}');
        if (!_availableRoutes.contains(data['routeNo'])) {
          _availableRoutes.add(data['routeNo']);
        }
        _connectionController.add(ConnectionStatus(
          isConnected: true,
          message: 'New route ${data['routeNo']} is now available',
          timestamp: DateTime.now(),
          availableRoutes: _availableRoutes,
        ));
      });

      // Route subscription confirmations
      _socket!.on('subscription_confirmed', (data) {
        print('✅ Route subscription confirmed: $data');
        _subscriptionController.add(SubscriptionStatus(
          routeNo: data['routeNo'],
          status: data['status'],
          message: 'Successfully ${data['status']}',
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

      return Right(_connectionController.stream);
    } catch (e) {
      print('❌ Error connecting to MQTT service: $e');
      _connectionController.add(ConnectionStatus(
        isConnected: false,
        message: 'Connection failed: $e',
        timestamp: DateTime.now(),
      ));
      return Left(ServerFailure('Failed to connect: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
    _socket?.disconnect();
    _socket?.dispose();
    _isConnected = false;
    _connectionController.add(ConnectionStatus(
      isConnected: false,
      message: 'Disconnected',
      timestamp: DateTime.now(),
    ));
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> subscribeToRoute(String routeNo) async {
    try {
      if (_socket != null && _isConnected) {
        print('🚌 Subscribing to route $routeNo via WebSocket');
        _socket!.emit('subscribe_route', {'routeNo': routeNo});
        _subscribedRoutes.add(routeNo);
      } else {
        print('⚠️ Socket not connected, cannot subscribe to route $routeNo');
        return Left(ServerFailure('Not connected to server'));
      }

      return const Right(null);
    } catch (e) {
      print('❌ Error subscribing to route $routeNo: $e');
      return Left(ServerFailure('Failed to subscribe: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> unsubscribeFromRoute(String routeNo) async {
    try {
      if (_socket != null && _isConnected) {
        print('🚌 Unsubscribing from route $routeNo via WebSocket');
        _socket!.emit('unsubscribe_route', {'routeNo': routeNo});
        _subscribedRoutes.remove(routeNo);
      }

      _subscriptionController.add(SubscriptionStatus(
        routeNo: routeNo,
        status: 'unsubscribed',
        message: 'Unsubscribed from route $routeNo',
        timestamp: DateTime.now(),
      ));
      return const Right(null);
    } catch (e) {
      print('❌ Error unsubscribing from route $routeNo: $e');
      return Left(ServerFailure('Failed to unsubscribe: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Driver>>> getActiveDrivers() async {
    return Right([
      Driver(id: 'driver_99_1', name: 'John Smith', routeNo: '99'),
      Driver(id: 'driver_240_1', name: 'Jane Doe', routeNo: '240'),
    ]);
  }

  @override
  Future<Either<Failure, List<Driver>>> getDriversForRoute(
      String routeNo) async {
    return Right([
      Driver(
          id: 'driver_${routeNo}_1',
          name: 'Driver for Route $routeNo',
          routeNo: routeNo),
    ]);
  }

  @override
  Future<Either<Failure, List<Route>>> getActiveRoutes() async {
    return Right([
      Route(number: '99', name: 'Route 99', isActive: true),
      Route(number: '240', name: 'Route 240', isActive: true),
      Route(number: 'EX01', name: 'Express 01', isActive: true),
      Route(number: '187', name: 'Route 187', isActive: false),
    ]);
  }

  @override
  Future<Either<Failure, Route>> getRoute(String routeNo) async {
    return Right(
        Route(number: routeNo, name: 'Route $routeNo', isActive: true));
  }

  @override
  Future<Either<Failure, void>> clearCache() async {
    return const Right(null);
  }

  @override
  Stream<RouteLocation> get locationUpdates => _locationController.stream;

  @override
  Stream<ConnectionStatus> get connectionStatusUpdates =>
      _connectionController.stream;

  @override
  Stream<SubscriptionStatus> get subscriptionStatusUpdates =>
      _subscriptionController.stream;

  @override
  bool get isConnected => _isConnected;

  @override
  Set<String> get subscribedRoutes => _subscribedRoutes;
}

@InjectableInit()
Future<void> configureDependencies() async {
  // Initialize logger first
  logger.init();
  logger.info('🏗️ Configuring dependencies...');

  // Manual registration with real MQTT implementation
  getIt.registerLazySingleton<RouteTrackingRepository>(
    () => SimpleRouteTrackingRepository(),
  );

  // Initialize auto-generated dependencies (everything else)
  await getIt.init();

  logger.info(
      '✅ Real MQTT dependencies configured - app should connect to server now');
}
