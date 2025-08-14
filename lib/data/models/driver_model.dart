import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/driver.dart';
import '../../domain/entities/route_location.dart';
import 'route_location_model.dart';

part 'driver_model.g.dart';

/// Data model for driver with JSON serialization
@JsonSerializable()
class DriverModel extends Driver {
  @JsonKey(fromJson: _routeLocationFromJson, toJson: _routeLocationToJson)
  @override
  final RouteLocation? currentLocation;

  const DriverModel({
    required String id,
    required String name,
    required String routeNo,
    this.currentLocation,
    DateTime? lastSeenAt,
    bool isOnline = false,
    double? speed,
    double? heading,
  }) : super(
          id: id,
          name: name,
          routeNo: routeNo,
          currentLocation: currentLocation,
          lastSeenAt: lastSeenAt,
          isOnline: isOnline,
          speed: speed,
          heading: heading,
        );

  /// Create from JSON
  factory DriverModel.fromJson(Map<String, dynamic> json) =>
      _$DriverModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$DriverModelToJson(this);

  /// Create from domain entity
  factory DriverModel.fromDomain(Driver driver) {
    return DriverModel(
      id: driver.id,
      name: driver.name,
      routeNo: driver.routeNo,
      currentLocation: driver.currentLocation,
      lastSeenAt: driver.lastSeenAt,
      isOnline: driver.isOnline,
      speed: driver.speed,
      heading: driver.heading,
    );
  }

  /// Convert to domain entity
  Driver toDomain() {
    return Driver(
      id: id,
      name: name,
      routeNo: routeNo,
      currentLocation: currentLocation,
      lastSeenAt: lastSeenAt,
      isOnline: isOnline,
      speed: speed,
      heading: heading,
    );
  }

  // Helper methods for JSON serialization of RouteLocation
  static RouteLocation? _routeLocationFromJson(Map<String, dynamic>? json) {
    return json != null ? RouteLocationModel.fromJson(json).toDomain() : null;
  }

  static Map<String, dynamic>? _routeLocationToJson(RouteLocation? location) {
    return location != null
        ? RouteLocationModel.fromDomain(location).toJson()
        : null;
  }
}
