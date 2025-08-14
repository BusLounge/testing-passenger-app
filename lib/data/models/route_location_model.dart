import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/route_location.dart';

part 'route_location_model.g.dart';

/// Data model for route location with JSON serialization
@JsonSerializable()
class RouteLocationModel extends RouteLocation {
  const RouteLocationModel({
    required String routeNo,
    required String driverId,
    required String driverName,
    required double latitude,
    required double longitude,
    required DateTime timestamp,
    String? messageType,
    double? speed,
    double? heading,
    double? accuracy,
  }) : super(
          routeNo: routeNo,
          driverId: driverId,
          driverName: driverName,
          latitude: latitude,
          longitude: longitude,
          timestamp: timestamp,
          messageType: messageType,
          speed: speed,
          heading: heading,
          accuracy: accuracy,
        );

  /// Create from JSON
  factory RouteLocationModel.fromJson(Map<String, dynamic> json) =>
      _$RouteLocationModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$RouteLocationModelToJson(this);

  /// Create from domain entity
  factory RouteLocationModel.fromDomain(RouteLocation location) {
    return RouteLocationModel(
      routeNo: location.routeNo,
      driverId: location.driverId,
      driverName: location.driverName,
      latitude: location.latitude,
      longitude: location.longitude,
      timestamp: location.timestamp,
      messageType: location.messageType,
      speed: location.speed,
      heading: location.heading,
      accuracy: location.accuracy,
    );
  }

  /// Convert to domain entity
  RouteLocation toDomain() {
    return RouteLocation(
      routeNo: routeNo,
      driverId: driverId,
      driverName: driverName,
      latitude: latitude,
      longitude: longitude,
      timestamp: timestamp,
      messageType: messageType,
      speed: speed,
      heading: heading,
      accuracy: accuracy,
    );
  }
}
