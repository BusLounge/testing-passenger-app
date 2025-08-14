/// API and network configuration constants
class ApiConstants {
  // Server Configuration
  static const String defaultServerUrl = 'http://15.206.195.178:8080';

  // Environment-based server URL
  static const String serverUrl = String.fromEnvironment(
    'SERVER_URL',
    defaultValue: defaultServerUrl,
  );

  // WebSocket Events
  static const String connectEvent = 'connect';
  static const String disconnectEvent = 'disconnect';
  static const String connectionStatusEvent = 'connection_status';
  static const String routeLocationUpdateEvent = 'route_location_update';
  static const String newRouteAvailableEvent = 'new_route_available';
  static const String routeInactiveEvent = 'route_inactive';
  static const String subscriptionConfirmedEvent = 'subscription_confirmed';

  // WebSocket Actions
  static const String subscribeRouteAction = 'subscribe_route';
  static const String unsubscribeRouteAction = 'unsubscribe_route';

  // Connection Configuration
  static const Duration connectionTimeout = Duration(seconds: 10);
  static const Duration pingTimeout = Duration(seconds: 5);
  static const Duration pingInterval = Duration(seconds: 25);
  static const int maxReconnectionAttempts = 5;

  // Headers
  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}
