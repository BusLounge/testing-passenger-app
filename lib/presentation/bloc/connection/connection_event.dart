part of 'connection_bloc.dart';

/// Base class for all connection-related events
abstract class ConnectionEvent extends Equatable {
  const ConnectionEvent();

  @override
  List<Object?> get props => [];
}

/// Event to request connection to server
class ConnectRequested extends ConnectionEvent {
  final String serverUrl;

  const ConnectRequested({required this.serverUrl});

  @override
  List<Object?> get props => [serverUrl];
}

/// Event to request disconnection from server
class DisconnectRequested extends ConnectionEvent {
  const DisconnectRequested();
}

/// Event when connection status changes
class ConnectionStatusChanged extends ConnectionEvent {
  final ConnectionStatus connectionStatus;

  const ConnectionStatusChanged(this.connectionStatus);

  @override
  List<Object?> get props => [connectionStatus];
}

/// Event when location update is received
class LocationUpdateReceived extends ConnectionEvent {
  final RouteLocation location;

  const LocationUpdateReceived(this.location);

  @override
  List<Object?> get props => [location];
}

/// Event to retry connection after failure
class ConnectionRetryRequested extends ConnectionEvent {
  final String serverUrl;

  const ConnectionRetryRequested({required this.serverUrl});

  @override
  List<Object?> get props => [serverUrl];
}
