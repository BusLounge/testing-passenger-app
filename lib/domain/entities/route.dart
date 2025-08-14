import 'package:equatable/equatable.dart';
import 'driver.dart';

/// Domain entity representing a bus route
class Route extends Equatable {
  final String number;
  final String? name;
  final String? description;
  final List<Driver> drivers;
  final bool isActive;
  final DateTime? lastUpdated;

  const Route({
    required this.number,
    this.name,
    this.description,
    this.drivers = const [],
    this.isActive = false,
    this.lastUpdated,
  });

  @override
  List<Object?> get props => [
        number,
        name,
        description,
        drivers,
        isActive,
        lastUpdated,
      ];

  /// Get count of active drivers
  int get activeDriverCount {
    return drivers.where((driver) => driver.isActive).length;
  }

  /// Get count of online drivers
  int get onlineDriverCount {
    return drivers.where((driver) => driver.isOnline).length;
  }

  /// Check if route has any active drivers
  bool get hasActiveDrivers => activeDriverCount > 0;

  /// Get display name for the route
  String get displayName {
    if (name != null && name!.isNotEmpty) {
      return '$number - $name';
    }
    return 'Route $number';
  }

  /// Create a copy with updated fields
  Route copyWith({
    String? number,
    String? name,
    String? description,
    List<Driver>? drivers,
    bool? isActive,
    DateTime? lastUpdated,
  }) {
    return Route(
      number: number ?? this.number,
      name: name ?? this.name,
      description: description ?? this.description,
      drivers: drivers ?? this.drivers,
      isActive: isActive ?? this.isActive,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Add a driver to the route
  Route addDriver(Driver driver) {
    final updatedDrivers = List<Driver>.from(drivers);

    // Remove existing driver with same ID if exists
    updatedDrivers.removeWhere((d) => d.id == driver.id);

    // Add the new/updated driver
    updatedDrivers.add(driver);

    return copyWith(
      drivers: updatedDrivers,
      isActive: true,
      lastUpdated: DateTime.now(),
    );
  }

  /// Remove a driver from the route
  Route removeDriver(String driverId) {
    final updatedDrivers = drivers.where((d) => d.id != driverId).toList();

    return copyWith(
      drivers: updatedDrivers,
      isActive: updatedDrivers.isNotEmpty,
      lastUpdated: DateTime.now(),
    );
  }

  /// Update driver status
  Route updateDriver(Driver updatedDriver) {
    final updatedDrivers = drivers.map((driver) {
      return driver.id == updatedDriver.id ? updatedDriver : driver;
    }).toList();

    return copyWith(
      drivers: updatedDrivers,
      lastUpdated: DateTime.now(),
    );
  }
}
