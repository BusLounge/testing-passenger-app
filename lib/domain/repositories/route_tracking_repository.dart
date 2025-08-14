import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/route_location.dart';
import '../entities/connection_status.dart';
import '../entities/subscription_status.dart';
import '../entities/driver.dart';
import '../entities/route.dart';

/// Repository interface for route tracking operations
abstract class RouteTrackingRepository {
  /// Connect to the server and return connection status stream
  Future<Either<Failure, Stream<ConnectionStatus>>> connect(String serverUrl);

  /// Disconnect from the server
  Future<Either<Failure, void>> disconnect();

  /// Subscribe to a specific route for location updates
  Future<Either<Failure, void>> subscribeToRoute(String routeNo);

  /// Unsubscribe from a specific route
  Future<Either<Failure, void>> unsubscribeFromRoute(String routeNo);

  /// Get stream of location updates for subscribed routes
  Stream<RouteLocation> get locationUpdates;

  /// Get stream of connection status changes
  Stream<ConnectionStatus> get connectionStatusUpdates;

  /// Get stream of subscription status changes
  Stream<SubscriptionStatus> get subscriptionStatusUpdates;

  /// Check if currently connected to server
  bool get isConnected;

  /// Get list of subscribed routes
  Set<String> get subscribedRoutes;

  /// Get current active drivers
  Future<Either<Failure, List<Driver>>> getActiveDrivers();

  /// Get drivers for a specific route
  Future<Either<Failure, List<Driver>>> getDriversForRoute(String routeNo);

  /// Get all active routes
  Future<Either<Failure, List<Route>>> getActiveRoutes();

  /// Get route information by route number
  Future<Either<Failure, Route?>> getRoute(String routeNo);

  /// Clear all cached data
  Future<Either<Failure, void>> clearCache();
}
