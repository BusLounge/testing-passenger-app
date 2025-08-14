import 'package:injectable/injectable.dart';
import '../repositories/route_tracking_repository.dart';

/// Use case for checking connection status
@injectable
class IsConnected {
  final RouteTrackingRepository repository;

  const IsConnected(this.repository);

  /// Check if currently connected to server
  bool call() {
    return repository.isConnected;
  }
}

/// Use case for getting subscribed routes
@injectable
class GetSubscribedRoutes {
  final RouteTrackingRepository repository;

  const GetSubscribedRoutes(this.repository);

  /// Get list of subscribed routes
  Set<String> call() {
    return repository.subscribedRoutes;
  }
}
