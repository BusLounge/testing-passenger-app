part of 'connection_bloc.dart';

/// Base class for all connection states
abstract class ConnectionState extends Equatable {
  const ConnectionState();

  /// Whether the connection is currently active
  bool get isConnected => false;

  /// Current server URL (if any)
  String? get serverUrl => null;

  @override
  List<Object?> get props => [];
}

/// Initial state when bloc is first created
class ConnectionInitial extends ConnectionState {
  const ConnectionInitial();
}

/// State when attempting to connect to server
class ConnectionConnecting extends ConnectionState {
  final String _serverUrl;

  const ConnectionConnecting({required String serverUrl})
      : _serverUrl = serverUrl;

  @override
  String? get serverUrl => _serverUrl;

  @override
  List<Object?> get props => [_serverUrl];
}

/// State when successfully connected to server
class ConnectionConnected extends ConnectionState {
  final String _serverUrl;
  final DateTime connectedAt;
  final RouteLocation? lastLocationUpdate;
  final DateTime? lastUpdateAt;

  const ConnectionConnected({
    required String serverUrl,
    required this.connectedAt,
    this.lastLocationUpdate,
    this.lastUpdateAt,
  }) : _serverUrl = serverUrl;

  @override
  bool get isConnected => true;

  @override
  String? get serverUrl => _serverUrl;

  @override
  List<Object?> get props => [
        _serverUrl,
        connectedAt,
        lastLocationUpdate,
        lastUpdateAt,
      ];

  /// Create a copy with updated values
  ConnectionConnected copyWith({
    String? serverUrl,
    DateTime? connectedAt,
    RouteLocation? lastLocationUpdate,
    DateTime? lastUpdateAt,
  }) {
    return ConnectionConnected(
      serverUrl: serverUrl ?? _serverUrl,
      connectedAt: connectedAt ?? this.connectedAt,
      lastLocationUpdate: lastLocationUpdate ?? this.lastLocationUpdate,
      lastUpdateAt: lastUpdateAt ?? this.lastUpdateAt,
    );
  }
}

/// State when disconnecting from server
class ConnectionDisconnecting extends ConnectionState {
  const ConnectionDisconnecting();
}

/// State when disconnected from server
class ConnectionDisconnected extends ConnectionState {
  const ConnectionDisconnected();
}

/// State when connection error occurs
class ConnectionError extends ConnectionState {
  final String message;
  final String _serverUrl;
  final DateTime? occurredAt;

  const ConnectionError({
    required this.message,
    required String serverUrl,
    DateTime? occurredAt,
  })  : _serverUrl = serverUrl,
        occurredAt = occurredAt ?? null;

  @override
  String? get serverUrl => _serverUrl;

  @override
  List<Object?> get props => [message, _serverUrl, occurredAt];
}

/// State when connection is being retried
class ConnectionRetrying extends ConnectionState {
  final String _serverUrl;
  final int attemptNumber;
  final String? lastError;

  const ConnectionRetrying({
    required String serverUrl,
    required this.attemptNumber,
    this.lastError,
  }) : _serverUrl = serverUrl;

  @override
  String? get serverUrl => _serverUrl;

  @override
  List<Object?> get props => [_serverUrl, attemptNumber, lastError];
}
