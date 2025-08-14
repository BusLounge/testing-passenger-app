import 'package:equatable/equatable.dart';
import 'route_location.dart';

/// Domain entity representing a driver
class Driver extends Equatable {
  final String id;
  final String name;
  final String routeNo;
  final RouteLocation? currentLocation;
  final DateTime? lastSeenAt;
  final bool isOnline;
  final double? speed;
  final double? heading;

  const Driver({
    required this.id,
    required this.name,
    required this.routeNo,
    this.currentLocation,
    this.lastSeenAt,
    this.isOnline = false,
    this.speed,
    this.heading,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        routeNo,
        currentLocation,
        lastSeenAt,
        isOnline,
        speed,
        heading,
      ];

  /// Get unique identifier combining route and driver ID
  String get uniqueId => '${routeNo}_$id';

  /// Check if driver was seen recently (within 30 seconds)
  bool get isRecent {
    if (lastSeenAt == null) return false;
    return DateTime.now().difference(lastSeenAt!).inSeconds < 30;
  }

  /// Check if driver is active (online and recent)
  bool get isActive => isOnline && isRecent;

  /// Create a copy with updated fields
  Driver copyWith({
    String? id,
    String? name,
    String? routeNo,
    RouteLocation? currentLocation,
    DateTime? lastSeenAt,
    bool? isOnline,
    double? speed,
    double? heading,
  }) {
    return Driver(
      id: id ?? this.id,
      name: name ?? this.name,
      routeNo: routeNo ?? this.routeNo,
      currentLocation: currentLocation ?? this.currentLocation,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      isOnline: isOnline ?? this.isOnline,
      speed: speed ?? this.speed,
      heading: heading ?? this.heading,
    );
  }

  /// Create driver from route location
  factory Driver.fromRouteLocation(RouteLocation location) {
    return Driver(
      id: location.driverId,
      name: location.driverName,
      routeNo: location.routeNo,
      currentLocation: location,
      lastSeenAt: location.timestamp,
      isOnline: true,
      speed: location.speed,
      heading: location.heading,
    );
  }
}
