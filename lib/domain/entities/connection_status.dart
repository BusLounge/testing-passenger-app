import 'package:equatable/equatable.dart';

/// Domain entity representing connection status
class ConnectionStatus extends Equatable {
  final bool isConnected;
  final String message;
  final DateTime timestamp;
  final List<String>? availableRoutes;
  final List<String>? activeRoutes;
  final String? newRoute;
  final String? inactiveRoute;

  const ConnectionStatus({
    required this.isConnected,
    required this.message,
    required this.timestamp,
    this.availableRoutes,
    this.activeRoutes,
    this.newRoute,
    this.inactiveRoute,
  });

  @override
  List<Object?> get props => [
        isConnected,
        message,
        timestamp,
        availableRoutes,
        activeRoutes,
        newRoute,
        inactiveRoute,
      ];

  /// Create a copy with updated fields
  ConnectionStatus copyWith({
    bool? isConnected,
    String? message,
    DateTime? timestamp,
    List<String>? availableRoutes,
    List<String>? activeRoutes,
    String? newRoute,
    String? inactiveRoute,
  }) {
    return ConnectionStatus(
      isConnected: isConnected ?? this.isConnected,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      availableRoutes: availableRoutes ?? this.availableRoutes,
      activeRoutes: activeRoutes ?? this.activeRoutes,
      newRoute: newRoute ?? this.newRoute,
      inactiveRoute: inactiveRoute ?? this.inactiveRoute,
    );
  }

  /// Create connection established status
  factory ConnectionStatus.connected({
    String message = 'Connected to server',
    List<String>? availableRoutes,
    List<String>? activeRoutes,
  }) {
    return ConnectionStatus(
      isConnected: true,
      message: message,
      timestamp: DateTime.now(),
      availableRoutes: availableRoutes,
      activeRoutes: activeRoutes,
    );
  }

  /// Create connection lost status
  factory ConnectionStatus.disconnected({
    String message = 'Disconnected from server',
  }) {
    return ConnectionStatus(
      isConnected: false,
      message: message,
      timestamp: DateTime.now(),
    );
  }

  /// Create connecting status
  factory ConnectionStatus.connecting({
    String message = 'Connecting to server...',
  }) {
    return ConnectionStatus(
      isConnected: false,
      message: message,
      timestamp: DateTime.now(),
    );
  }
}
