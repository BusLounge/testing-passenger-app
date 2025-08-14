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
  final StreamController<domain.ConnectionStatus> _connectionController = StreamController.broadcast();
  final StreamController<RouteLocation> _locationController = StreamController.broadcast();
  final StreamController<domain.SubscriptionStatus> _subscriptionController = StreamController.broadcast();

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
  Stream<domain.ConnectionStatus> get connectionStatusStream => _connectionController.stream;

  @override
  Stream<RouteLocation> get locationUpdatesStream => _locationController.stream;

  @override
  Stream<domain.SubscriptionStatus> get subscriptionStatusStream => _subscriptionController.stream;

  @override
  Future<Either<Failure, void>> connect(String serverUrl) async {
    try {
      await remoteDataSource.connect(serverUrl);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
    try {
      await remoteDataSource.disconnect();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to disconnect: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> subscribeToRoute(String routeNo) async {
    try {
      await remoteDataSource.subscribeToRoute(routeNo);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to subscribe: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> unsubscribeFromRoute(String routeNo) async {
    try {
      await remoteDataSource.unsubscribeFromRoute(routeNo);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to unsubscribe: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Driver>>> getActiveDrivers() async {
    try {
      // Mock implementation - in a real app this would come from the server
      final List<Driver> drivers = [];
      
      // Create drivers based on available routes
      for (final route in _availableRoutes) {
        drivers.add(Driver(
          id: 'driver_${route}_1',
          name: 'Driver for Route $route',
          routeNo: route,
        ));
      }
      
      return Right(drivers);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get active drivers: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Driver>>> getDriversForRoute(String routeNo) async {
    try {
      // Mock implementation - in a real app this would come from the server
      return Right([
        Driver(
          id: 'driver_${routeNo}_1',
          name: 'Driver for Route $routeNo',
          routeNo: routeNo,
        ),
      ]);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get drivers for route: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Route>>> getActiveRoutes() async {
    try {
      final routes = _availableRoutes.map((routeNo) => Route(
        id: routeNo,
        routeNo: routeNo,
        name: 'Route $routeNo',
        description: 'Bus route $routeNo',
        isActive: true,
      )).toList();
      
      return Right(routes);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get active routes: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Route>>> getAvailableRoutes() async {
    try {
      final routes = _availableRoutes.map((routeNo) => Route(
        id: routeNo,
        routeNo: routeNo,
        name: 'Route $routeNo',
        description: 'Bus route $routeNo',
        isActive: true,
      )).toList();
      
      return Right(routes);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get available routes: $e'));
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
  ) {
    _setupDataSourceListeners();
  }

  @override
  Future<Either<Failure, Stream<ConnectionStatus>>> connect(String serverUrl) async {
    try {
      // Check network connectivity
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure('No internet connection available'));
      }

      final success = await _webSocketDataSource.connect();
      
      if (success) {
        _isConnected = true;
        logger.info('Successfully connected to WebSocket server: $serverUrl');
        return Right(connectionStatusUpdates);
      } else {
        logger.warning('WebSocket connection attempt failed');
        return Left(ConnectionFailure('Failed to connect to server'));
      }
    } on WebSocketException catch (e) {
      logger.error('WebSocket error during connection: $e');
      return Left(_mapWebSocketExceptionToFailure(e));
    } on NetworkException catch (e) {
      logger.error('Network error during connection: $e');
      return Left(NetworkFailure(e.message));
    } catch (e) {
      logger.error('Unexpected error during connection: $e');
      return Left(UnknownFailure('Failed to connect: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
    try {
      final result = await _webSocketDataSource.disconnect();
      
      if (result) {
        _isConnected = false;
        _subscribedRoutes.clear();
        logger.info('Successfully disconnected from WebSocket server');
        return const Right(null);
      } else {
        logger.warning('WebSocket disconnection attempt returned false');
        return Left(ConnectionFailure('Failed to disconnect properly'));
      }
    } on WebSocketException catch (e) {
      logger.error('WebSocket error during disconnection: $e');
      return Left(_mapWebSocketExceptionToFailure(e));
    } catch (e) {
      logger.error('Unexpected error during disconnection: $e');
      return Left(UnknownFailure('Failed to disconnect: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> subscribeToRoute(String routeNo) async {
    try {
      // Check network connectivity
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure('No internet connection available'));
      }

      if (!_isConnected) {
        return Left(ConnectionFailure('Not connected to server'));
      }

      final result = await _webSocketDataSource.subscribeToRoute(routeNo);
      
      if (result) {
        _subscribedRoutes.add(routeNo);
        logger.info('Successfully subscribed to route: $routeNo');
        return const Right(null);
      } else {
        return Left(ServerFailure('Failed to subscribe to route: $routeNo'));
      }
    } on WebSocketException catch (e) {
      logger.error('WebSocket error during route subscription: $e');
      return Left(_mapWebSocketExceptionToFailure(e));
    } on NetworkException catch (e) {
      logger.error('Network error during route subscription: $e');
      return Left(NetworkFailure(e.message));
    } catch (e) {
      logger.error('Unexpected error during route subscription: $e');
      return Left(UnknownFailure('Failed to subscribe to route: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> unsubscribeFromRoute(String routeNo) async {
    try {
      final result = await _webSocketDataSource.unsubscribeFromRoute(routeNo);
      
      if (result) {
        _subscribedRoutes.remove(routeNo);
        logger.info('Successfully unsubscribed from route: $routeNo');
        return const Right(null);
      } else {
        return Left(ServerFailure('Failed to unsubscribe from route: $routeNo'));
      }
    } on WebSocketException catch (e) {
      logger.error('WebSocket error during route unsubscription: $e');
      return Left(_mapWebSocketExceptionToFailure(e));
    } catch (e) {
      logger.error('Unexpected error during route unsubscription: $e');
      return Left(UnknownFailure('Failed to unsubscribe from route: ${e.toString()}'));
    }
  }

  @override
  Stream<RouteLocation> get locationUpdates => _locationController.stream;

  @override
  Stream<ConnectionStatus> get connectionStatusUpdates => _connectionController.stream;

  @override
  Stream<SubscriptionStatus> get subscriptionStatusUpdates => _subscriptionController.stream;

  @override
  bool get isConnected => _isConnected;

  @override
  Set<String> get subscribedRoutes => Set.from(_subscribedRoutes);

  @override
  Future<Either<Failure, List<Driver>>> getActiveDrivers() async {
    try {
      // Check if we have valid cached data
      if (_isCacheValid(_driversCacheTimestamp) && _cachedDrivers != null) {
        logger.debug('Returning cached drivers data');
        final entities = _cachedDrivers!.map((model) => model.toDomain()).toList();
        return Right(entities);
      }

      // Check network connectivity
      if (!await _networkInfo.isConnected) {
        // Return cached data if available, even if expired
        if (_cachedDrivers != null) {
          logger.warning('No internet connection, returning stale cached drivers');
          final entities = _cachedDrivers!.map((model) => model.toDomain()).toList();
          return Right(entities);
        }
        return Left(NetworkFailure('No internet connection and no cached data available'));
      }

      final models = await _webSocketDataSource.getAvailableDrivers();
      
      // Cache the results
      _cachedDrivers = models;
      _driversCacheTimestamp = DateTime.now();
      
      // Convert to domain entities
      final entities = models.map((model) => model.toDomain()).toList();
      
      logger.info('Successfully retrieved ${entities.length} active drivers');
      return Right(entities);
    } on WebSocketException catch (e) {
      logger.error('WebSocket error getting active drivers: $e');
      return Left(_mapWebSocketExceptionToFailure(e));
    } on NetworkException catch (e) {
      logger.error('Network error getting active drivers: $e');
      return Left(NetworkFailure(e.message));
    } catch (e) {
      logger.error('Unexpected error getting active drivers: $e');
      return Left(UnknownFailure('Failed to get active drivers: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Driver>>> getDriversForRoute(String routeNo) async {
    try {
      // Check network connectivity
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure('No internet connection available'));
      }

      // For now, filter active drivers by route
      // In a real implementation, this would be a separate API call
      final activeDriversResult = await getActiveDrivers();
      
      return activeDriversResult.fold(
        (failure) => Left(failure),
        (drivers) {
          // Filter drivers that are on this route
          final routeDrivers = drivers.where((driver) => 
            driver.routeNo == routeNo
          ).toList();
          
          logger.info('Found ${routeDrivers.length} drivers for route: $routeNo');
          return Right(routeDrivers);
        },
      );
    } catch (e) {
      logger.error('Unexpected error getting drivers for route: $e');
      return Left(UnknownFailure('Failed to get drivers for route: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Route>>> getActiveRoutes() async {
    try {
      // Check if we have valid cached data
      if (_isCacheValid(_routesCacheTimestamp) && _cachedRoutes != null) {
        logger.debug('Returning cached routes data');
        final entities = _cachedRoutes!.map((model) => model.toDomain()).toList();
        return Right(entities);
      }

      // Check network connectivity
      if (!await _networkInfo.isConnected) {
        // Return cached data if available, even if expired
        if (_cachedRoutes != null) {
          logger.warning('No internet connection, returning stale cached routes');
          final entities = _cachedRoutes!.map((model) => model.toDomain()).toList();
          return Right(entities);
        }
        return Left(NetworkFailure('No internet connection and no cached data available'));
      }

      final models = await _webSocketDataSource.getAvailableRoutes();
      
      // Cache the results
      _cachedRoutes = models;
      _routesCacheTimestamp = DateTime.now();
      
      // Convert to domain entities
      final entities = models.map((model) => model.toDomain()).toList();
      
      logger.info('Successfully retrieved ${entities.length} active routes');
      return Right(entities);
    } on WebSocketException catch (e) {
      logger.error('WebSocket error getting active routes: $e');
      return Left(_mapWebSocketExceptionToFailure(e));
    } on NetworkException catch (e) {
      logger.error('Network error getting active routes: $e');
      return Left(NetworkFailure(e.message));
    } catch (e) {
      logger.error('Unexpected error getting active routes: $e');
      return Left(UnknownFailure('Failed to get active routes: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Route?>> getRoute(String routeNo) async {
    try {
      // First try to get from cached data
      if (_cachedRoutes != null) {
        final cachedRoute = _cachedRoutes!
            .where((route) => route.number == routeNo)
            .firstOrNull;
        
        if (cachedRoute != null) {
          logger.debug('Returning cached route: $routeNo');
          return Right(cachedRoute.toDomain());
        }
      }

      // If not in cache, get all routes and find the specific one
      final routesResult = await getActiveRoutes();
      
      return routesResult.fold(
        (failure) => Left(failure),
        (routes) {
          final route = routes.where((r) => r.number == routeNo).firstOrNull;
          logger.info('Found route: $routeNo -> ${route != null}');
          return Right(route);
        },
      );
    } catch (e) {
      logger.error('Unexpected error getting route: $e');
      return Left(UnknownFailure('Failed to get route: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> clearCache() async {
    try {
      _cachedDrivers = null;
      _cachedRoutes = null;
      _driversCacheTimestamp = null;
      _routesCacheTimestamp = null;
      
      logger.info('Repository cache cleared');
      return const Right(null);
    } catch (e) {
      logger.error('Error clearing cache: $e');
      return Left(UnknownFailure('Failed to clear cache: ${e.toString()}'));
    }
  }

  /// Maps WebSocket exceptions to appropriate failures
  Failure _mapWebSocketExceptionToFailure(WebSocketException exception) {
    // Since WebSocketException doesn't have a type property in our current definition,
    // we'll map based on the message content for now
    final message = exception.message.toLowerCase();
    
    if (message.contains('connection') || message.contains('connect')) {
      return ConnectionFailure(exception.message);
    } else if (message.contains('auth')) {
      return ServerFailure(exception.message);
    } else if (message.contains('timeout')) {
      return NetworkFailure(exception.message);
    } else if (message.contains('server')) {
      return ServerFailure(exception.message);
    } else {
      return UnknownFailure(exception.message);
    }
  }

  /// Checks if cached data is still valid
  bool _isCacheValid(DateTime? timestamp) {
    if (timestamp == null) return false;
    
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    return difference < _cacheExpiry;
  }

  /// Sets up listeners to data source streams
  void _setupDataSourceListeners() {
    // Listen to location updates from data source
    _webSocketDataSource.trackRouteLocation('').listen(
      (locationModel) {
        try {
          final entity = locationModel.toDomain();
          _locationController.add(entity);
        } catch (e) {
          logger.error('Error converting location model: $e');
        }
      },
      onError: (error) {
        logger.error('Location stream error: $error');
      },
    );

    // Listen to connection status from data source
    _webSocketDataSource.getConnectionStatus().listen(
      (statusModel) {
        try {
          final entity = statusModel.toDomain();
          _connectionController.add(entity);
          _isConnected = entity.isConnected;
        } catch (e) {
          logger.error('Error converting connection status model: $e');
        }
      },
      onError: (error) {
        logger.error('Connection status stream error: $error');
      },
    );

    // Listen to subscription status from data source
    _webSocketDataSource.getSubscriptionStatus().listen(
      (statusModel) {
        try {
          final entity = statusModel.toDomain();
          _subscriptionController.add(entity);
        } catch (e) {
          logger.error('Error converting subscription status model: $e');
        }
      },
      onError: (error) {
        logger.error('Subscription status stream error: $error');
      },
    );
  }

  /// Clean up resources
  void dispose() {
    _locationController.close();
    _connectionController.close();
    _subscriptionController.close();
  }
}
