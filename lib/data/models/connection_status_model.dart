import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/connection_status.dart';

part 'connection_status_model.g.dart';

/// Data model for connection status with JSON serialization
@JsonSerializable()
class ConnectionStatusModel extends ConnectionStatus {
  const ConnectionStatusModel({
    required bool isConnected,
    required String message,
    required DateTime timestamp,
    List<String>? availableRoutes,
    List<String>? activeRoutes,
    String? newRoute,
    String? inactiveRoute,
  }) : super(
          isConnected: isConnected,
          message: message,
          timestamp: timestamp,
          availableRoutes: availableRoutes,
          activeRoutes: activeRoutes,
          newRoute: newRoute,
          inactiveRoute: inactiveRoute,
        );

  /// Create from JSON
  factory ConnectionStatusModel.fromJson(Map<String, dynamic> json) =>
      _$ConnectionStatusModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$ConnectionStatusModelToJson(this);

  /// Create from domain entity
  factory ConnectionStatusModel.fromDomain(ConnectionStatus status) {
    return ConnectionStatusModel(
      isConnected: status.isConnected,
      message: status.message,
      timestamp: status.timestamp,
      availableRoutes: status.availableRoutes,
      activeRoutes: status.activeRoutes,
      newRoute: status.newRoute,
      inactiveRoute: status.inactiveRoute,
    );
  }

  /// Convert to domain entity
  ConnectionStatus toDomain() {
    return ConnectionStatus(
      isConnected: isConnected,
      message: message,
      timestamp: timestamp,
      availableRoutes: availableRoutes,
      activeRoutes: activeRoutes,
      newRoute: newRoute,
      inactiveRoute: inactiveRoute,
    );
  }
}
