part of 'route_subscription_bloc.dart';

/// Base class for all route subscription states
abstract class RouteSubscriptionState extends Equatable {
  const RouteSubscriptionState();

  /// List of available routes
  List<Route> get routes => const [];

  /// Set of currently subscribed route numbers
  Set<String> get subscribedRoutes => const {};

  @override
  List<Object?> get props => [routes, subscribedRoutes];
}

/// Initial state when bloc is first created
class RouteSubscriptionInitial extends RouteSubscriptionState {
  const RouteSubscriptionInitial();
}

/// State when loading available routes
class RouteSubscriptionLoading extends RouteSubscriptionState {
  final List<Route> _routes;
  final Set<String> _subscribedRoutes;

  const RouteSubscriptionLoading({
    List<Route> routes = const [],
    Set<String> subscribedRoutes = const {},
  })  : _routes = routes,
        _subscribedRoutes = subscribedRoutes;

  @override
  List<Route> get routes => _routes;

  @override
  Set<String> get subscribedRoutes => _subscribedRoutes;

  @override
  List<Object?> get props => [_routes, _subscribedRoutes];
}

/// State when routes are loaded successfully
class RouteSubscriptionLoaded extends RouteSubscriptionState {
  final List<Route> _routes;
  final Set<String> _subscribedRoutes;

  const RouteSubscriptionLoaded({
    required List<Route> routes,
    required Set<String> subscribedRoutes,
  })  : _routes = routes,
        _subscribedRoutes = subscribedRoutes;

  @override
  List<Route> get routes => _routes;

  @override
  Set<String> get subscribedRoutes => _subscribedRoutes;

  @override
  List<Object?> get props => [_routes, _subscribedRoutes];
}

/// State when processing a subscription/unsubscription
class RouteSubscriptionProcessing extends RouteSubscriptionState {
  final List<Route> _routes;
  final Set<String> _subscribedRoutes;
  final String processingRoute;

  const RouteSubscriptionProcessing({
    required List<Route> routes,
    required Set<String> subscribedRoutes,
    required this.processingRoute,
  })  : _routes = routes,
        _subscribedRoutes = subscribedRoutes;

  @override
  List<Route> get routes => _routes;

  @override
  Set<String> get subscribedRoutes => _subscribedRoutes;

  @override
  List<Object?> get props => [_routes, _subscribedRoutes, processingRoute];
}

/// State when an error occurs
class RouteSubscriptionError extends RouteSubscriptionState {
  final String message;
  final List<Route> _routes;
  final Set<String> _subscribedRoutes;
  final DateTime? occurredAt;

  const RouteSubscriptionError({
    required this.message,
    required List<Route> routes,
    required Set<String> subscribedRoutes,
    DateTime? occurredAt,
  })  : _routes = routes,
        _subscribedRoutes = subscribedRoutes,
        occurredAt = occurredAt ?? null;

  @override
  List<Route> get routes => _routes;

  @override
  Set<String> get subscribedRoutes => _subscribedRoutes;

  @override
  List<Object?> get props => [message, _routes, _subscribedRoutes, occurredAt];
}
