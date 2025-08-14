import 'package:equatable/equatable.dart';

/// Domain entity representing a driver's location on a route
class RouteLocation extends Equatable {
  final String routeNo;
  final String driverId;
  final String driverName;
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String? messageType;
  final double? speed;
  final double? heading;
  final double? accuracy;

  const RouteLocation({
    required this.routeNo,
    required this.driverId,
    required this.driverName,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.messageType,
    this.speed,
    this.heading,
    this.accuracy,
  });

  /// Create a unique identifier for each driver on a route
  String get uniqueId => '${routeNo}_$driverId';

  /// Check if location data is valid
  bool get isValid {
    return routeNo.isNotEmpty &&
        driverId.isNotEmpty &&
        driverName.isNotEmpty &&
        latitude.abs() <= 90 &&
        longitude.abs() <= 180 &&
        (latitude != 0 || longitude != 0);
  }

  /// Check if the location update is recent
  bool get isRecent {
    final now = DateTime.now();
    return now.difference(timestamp).inMinutes < 5;
  }

  @override
  List<Object?> get props => [
        routeNo,
        driverId,
        driverName,
        latitude,
        longitude,
        timestamp,
        messageType,
        speed,
        heading,
        accuracy,
      ];

  /// Create a copy with updated fields
  RouteLocation copyWith({
    String? routeNo,
    String? driverId,
    String? driverName,
    double? latitude,
    double? longitude,
    DateTime? timestamp,
    String? messageType,
    double? speed,
    double? heading,
    double? accuracy,
  }) {
    return RouteLocation(
      routeNo: routeNo ?? this.routeNo,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timestamp: timestamp ?? this.timestamp,
      messageType: messageType ?? this.messageType,
      speed: speed ?? this.speed,
      heading: heading ?? this.heading,
      accuracy: accuracy ?? this.accuracy,
    );
  }
}
