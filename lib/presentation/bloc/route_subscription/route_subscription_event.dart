part of 'route_subscription_bloc.dart';

/// Base class for all route subscription events
abstract class RouteSubscriptionEvent extends Equatable {
  const RouteSubscriptionEvent();

  @override
  List<Object?> get props => [];
}

/// Event to request loading of available routes
class LoadAvailableRoutesRequested extends RouteSubscriptionEvent {
  const LoadAvailableRoutesRequested();
}

/// Event to request subscription to a route
class RouteSubscriptionRequested extends RouteSubscriptionEvent {
  final String routeNo;

  const RouteSubscriptionRequested({required this.routeNo});

  @override
  List<Object?> get props => [routeNo];
}

/// Event to request unsubscription from a route
class RouteUnsubscriptionRequested extends RouteSubscriptionEvent {
  final String routeNo;

  const RouteUnsubscriptionRequested({required this.routeNo});

  @override
  List<Object?> get props => [routeNo];
}

/// Event when subscription status changes
class SubscriptionStatusChanged extends RouteSubscriptionEvent {
  final SubscriptionStatus subscriptionStatus;

  const SubscriptionStatusChanged(this.subscriptionStatus);

  @override
  List<Object?> get props => [subscriptionStatus];
}

/// Event to refresh/reload available routes
class RefreshRoutesRequested extends RouteSubscriptionEvent {
  const RefreshRoutesRequested();
}
