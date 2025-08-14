import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/route.dart';
import '../../domain/entities/driver.dart';
import 'driver_model.dart';

part 'route_model.g.dart';

/// Data model for route with JSON serialization
@JsonSerializable()
class RouteModel extends Route {
  @JsonKey(fromJson: _driversFromJson, toJson: _driversToJson)
  @override
  final List<Driver> drivers;

  const RouteModel({
    required String number,
    String? name,
    String? description,
    this.drivers = const [],
    bool isActive = false,
    DateTime? lastUpdated,
  }) : super(
          number: number,
          name: name,
          description: description,
          drivers: drivers,
          isActive: isActive,
          lastUpdated: lastUpdated,
        );

  /// Create from JSON
  factory RouteModel.fromJson(Map<String, dynamic> json) =>
      _$RouteModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$RouteModelToJson(this);

  /// Create from domain entity
  factory RouteModel.fromDomain(Route route) {
    return RouteModel(
      number: route.number,
      name: route.name,
      description: route.description,
      drivers: route.drivers,
      isActive: route.isActive,
      lastUpdated: route.lastUpdated,
    );
  }

  /// Convert to domain entity
  Route toDomain() {
    return Route(
      number: number,
      name: name,
      description: description,
      drivers: drivers,
      isActive: isActive,
      lastUpdated: lastUpdated,
    );
  }

  // Helper methods for JSON serialization of drivers list
  static List<Driver> _driversFromJson(List<dynamic>? json) {
    return json
            ?.map((e) =>
                DriverModel.fromJson(e as Map<String, dynamic>).toDomain())
            .toList() ??
        [];
  }

  static List<Map<String, dynamic>> _driversToJson(List<Driver>? drivers) {
    return drivers?.map((e) => DriverModel.fromDomain(e).toJson()).toList() ??
        [];
  }
}
