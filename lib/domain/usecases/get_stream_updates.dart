import 'package:injectable/injectable.dart';
import '../entities/route_location.dart';
import '../entities/connection_status.dart';
import '../entities/subscription_status.dart';
import '../repositories/route_tracking_repository.dart';

/// Use case for getting real-time location updates
@injectable
class GetLocationUpdates {
  final RouteTrackingRepository repository;

  const GetLocationUpdates(this.repository);

  /// Get stream of location updates for subscribed routes
  Stream<RouteLocation> call() {
    return repository.locationUpdates;
  }
}

/// Use case for getting connection status updates
@injectable
class GetConnectionStatusUpdates {
  final RouteTrackingRepository repository;

  const GetConnectionStatusUpdates(this.repository);

  /// Get stream of connection status changes
  Stream<ConnectionStatus> call() {
    return repository.connectionStatusUpdates;
  }
}

/// Use case for getting subscription status updates
@injectable
class GetSubscriptionStatusUpdates {
  final RouteTrackingRepository repository;

  const GetSubscriptionStatusUpdates(this.repository);

  /// Get stream of subscription status changes
  Stream<SubscriptionStatus> call() {
    return repository.subscriptionStatusUpdates;
  }
}
