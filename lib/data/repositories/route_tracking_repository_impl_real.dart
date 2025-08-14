import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/connection_status.dart' as domain;
import '../../domain/entities/route_location.dart';
import '../../domain/entities/subscription_status.dart' as domain;
import '../../domain/entities/driver.dart';
import '../../domain/entities/route.dart';
import '../../domain/repositories/route_tracking_repository.dart';
import '../datasources/mqtt_remote_data_source.dart';

@LazySingleton(as: RouteTrackingRepository)
class RouteTrackingRepositoryImpl implements RouteTrackingRepository {
  final MqttRemoteDataSource remoteDataSource;
  final StreamController<domain.ConnectionStatus> _connectionController =
      StreamController.broadcast();
  final StreamController<RouteLocation> _locationController =
      StreamController.broadcast();
  final StreamController<domain.SubscriptionStatus> _subscriptionController =
      StreamController.broadcast();

  // Store latest connection info
  List<String> _availableRoutes = [];
  RouteLocation? _lastLocationUpdate;

  RouteTrackingRepositoryImpl({
    required this.remoteDataSource,
  }) {
    _setupDataSourceListeners();
  }

  void _setupDataSourceListeners() {
    // Listen to connection status from data source
    remoteDataSource.connectionStream.listen((status) {
      _availableRoutes = status.availableRoutes ?? [];

      _connectionController.add(domain.ConnectionStatus(
        isConnected: status.isConnected,
        message: status.message,
        timestamp: status.timestamp,
        availableRoutes: status.availableRoutes ?? [],
      ));
    });

    // Listen to location updates from data source
    remoteDataSource.locationStream.listen((location) {
      _lastLocationUpdate = location;
      _locationController.add(location);
    });

    // Listen to subscription status from data source
    remoteDataSource.subscriptionStream.listen((status) {
      _subscriptionController.add(domain.SubscriptionStatus(
        routeNo: status.routeNo,
        status: status.status,
        message: 'Successfully ${status.status}',
        timestamp: status.timestamp,
      ));
    });
  }

  @override
  Stream<domain.ConnectionStatus> get connectionStatusStream =>
      _connectionController.stream;

  @override
  Stream<RouteLocation> get locationUpdatesStream => _locationController.stream;

  @override
  Stream<domain.SubscriptionStatus> get subscriptionStatusStream =>
      _subscriptionController.stream;

  @override
  Future<Either<Failure, void>> connect(String serverUrl) async {
    try {
      await remoteDataSource.connect(serverUrl);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
    try {
      await remoteDataSource.disconnect();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to disconnect: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> subscribeToRoute(String routeNo) async {
    try {
      await remoteDataSource.subscribeToRoute(routeNo);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to subscribe: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> unsubscribeFromRoute(String routeNo) async {
    try {
      await remoteDataSource.unsubscribeFromRoute(routeNo);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to unsubscribe: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Driver>>> getActiveDrivers() async {
    try {
      // Create drivers based on available routes
      final List<Driver> drivers = [];
      for (final route in _availableRoutes) {
        drivers.add(Driver(
          id: 'driver_${route}_1',
          name: 'Driver for Route $route',
          routeNo: route,
        ));
      }
      return Right(drivers);
    } catch (e) {
      return Left(ServerFailure('Failed to get active drivers: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Driver>>> getDriversForRoute(
      String routeNo) async {
    try {
      return Right([
        Driver(
          id: 'driver_${routeNo}_1',
          name: 'Driver for Route $routeNo',
          routeNo: routeNo,
        ),
      ]);
    } catch (e) {
      return Left(ServerFailure('Failed to get drivers for route: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Route>>> getActiveRoutes() async {
    try {
      final routes = _availableRoutes
          .map((routeNo) => Route(
                id: routeNo,
                routeNo: routeNo,
                name: 'Route $routeNo',
                description: 'Bus route $routeNo',
                isActive: true,
              ))
          .toList();

      return Right(routes);
    } catch (e) {
      return Left(ServerFailure('Failed to get active routes: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Route>>> getAvailableRoutes() async {
    try {
      final routes = _availableRoutes
          .map((routeNo) => Route(
                id: routeNo,
                routeNo: routeNo,
                name: 'Route $routeNo',
                description: 'Bus route $routeNo',
                isActive: true,
              ))
          .toList();

      return Right(routes);
    } catch (e) {
      return Left(ServerFailure('Failed to get available routes: $e'));
    }
  }

  @override
  bool get isConnected => remoteDataSource.isConnected;

  @override
  Set<String> get subscribedRoutes => remoteDataSource.subscribedRoutes;

  @override
  RouteLocation? get lastLocationUpdate => _lastLocationUpdate;

  void dispose() {
    _connectionController.close();
    _locationController.close();
    _subscriptionController.close();
  }
}
