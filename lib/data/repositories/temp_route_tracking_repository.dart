import 'dart:async';
import 'package:dartz/dartz.dart';

import '../../domain/entities/connection_status.dart';
import '../../domain/entities/driver.dart';
import '../../domain/entities/route.dart';
import '../../domain/entities/route_location.dart';
import '../../domain/entities/subscription_status.dart';
import '../../domain/repositories/route_tracking_repository.dart';
import '../../core/errors/failures.dart';

/// Temporary mock repository to get the app running
/// This will be replaced with the full implementation once DI is working
class TempRouteTrackingRepository implements RouteTrackingRepository {
  final StreamController<RouteLocation> _locationController =
      StreamController<RouteLocation>.broadcast();
  final StreamController<ConnectionStatus> _connectionController =
      StreamController<ConnectionStatus>.broadcast();
  final StreamController<SubscriptionStatus> _subscriptionController =
      StreamController<SubscriptionStatus>.broadcast();

  final Set<String> _subscribedRoutes = {'99', '240'};
  bool _isConnected = false;

  @override
  Future<Either<Failure, Stream<ConnectionStatus>>> connect(
      String serverUrl) async {
    // Return a mock connection stream
    _connectionController.add(ConnectionStatus(
      isConnected: false,
      message: 'Connecting...',
      timestamp: DateTime.now(),
    ));

    // Simulate successful connection after 2 seconds
    Timer(const Duration(seconds: 2), () {
      _isConnected = true;
      _connectionController.add(ConnectionStatus(
        isConnected: true,
        message: 'Connected to $serverUrl',
        timestamp: DateTime.now(),
        availableRoutes: ['99', '240', 'EX01', '187'],
      ));
    });

    return Right(_connectionController.stream);
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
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
    _subscribedRoutes.add(routeNo);
    _subscriptionController.add(SubscriptionStatus(
      routeNo: routeNo,
      status: 'subscribed',
      timestamp: DateTime.now(),
      message: 'Successfully subscribed to route $routeNo',
    ));
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> unsubscribeFromRoute(String routeNo) async {
    _subscribedRoutes.remove(routeNo);
    _subscriptionController.add(SubscriptionStatus(
      routeNo: routeNo,
      status: 'unsubscribed',
      timestamp: DateTime.now(),
      message: 'Unsubscribed from route $routeNo',
    ));
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<Driver>>> getActiveDrivers() async {
    // Return mock drivers
    return Right([
      const Driver(
        id: '1',
        name: 'John Doe',
        routeNo: '99',
        isOnline: true,
      ),
      const Driver(
        id: '2',
        name: 'Jane Smith',
        routeNo: '240',
        isOnline: true,
      ),
    ]);
  }

  @override
  Future<Either<Failure, List<Driver>>> getDriversForRoute(
      String routeNo) async {
    return Right([
      Driver(
        id: '1',
        name: 'Route $routeNo Driver',
        routeNo: routeNo,
        isOnline: true,
        lastSeenAt: DateTime.now(),
      ),
    ]);
  }

  @override
  Future<Either<Failure, List<Route>>> getActiveRoutes() async {
    return const Right([
      Route(number: '99', name: 'Route 99', isActive: true),
      Route(number: '240', name: 'Route 240', isActive: true),
      Route(number: 'EX01', name: 'Express 01', isActive: true),
      Route(number: '187', name: 'Route 187', isActive: true),
    ]);
  }

  @override
  Future<Either<Failure, Route?>> getRoute(String routeNo) async {
    return Right(
        Route(number: routeNo, name: 'Route $routeNo', isActive: true));
  }

  @override
  Future<Either<Failure, void>> clearCache() async {
    return const Right(null);
  }

  // Getter implementations
  @override
  Stream<RouteLocation> get locationUpdates {
    // Start a timer to generate mock location updates
    Timer.periodic(const Duration(seconds: 5), (timer) {
      _locationController.add(RouteLocation(
        routeNo: '99',
        driverId: '1',
        driverName: 'Mock Driver',
        latitude: 7.2906 + (timer.tick * 0.001), // Simulate movement
        longitude: 80.6337 + (timer.tick * 0.001),
        timestamp: DateTime.now(),
      ));
    });

    return _locationController.stream;
  }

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
