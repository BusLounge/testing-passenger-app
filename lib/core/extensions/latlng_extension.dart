import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import '../utils/map_utils.dart';

/// Extension methods for LatLng
extension LatLngExtension on LatLng {
  /// Format coordinates for display with specified decimal places
  String formatted({int decimals = 4}) =>
      MapUtils.formatCoordinates(this, decimals: decimals);

  /// Get latitude formatted for display
  String get formattedLatitude => MapUtils.formatCoordinate(latitude);

  /// Get longitude formatted for display
  String get formattedLongitude => MapUtils.formatCoordinate(longitude);

  /// Calculate distance to another point in kilometers
  double distanceTo(LatLng other) => MapUtils.calculateDistance(this, other);

  /// Check if this point is within radius of another point
  bool isWithinRadiusOf(LatLng center, double radiusInKm) {
    return MapUtils.isWithinRadius(center, this, radiusInKm);
  }

  /// Create a small bounds around this point
  LatLngBounds toBounds({double margin = 0.001}) {
    return LatLngBounds(
      LatLng(latitude - margin, longitude - margin),
      LatLng(latitude + margin, longitude + margin),
    );
  }

  /// Check if coordinates are valid (not null/zero/invalid range)
  bool get isValid {
    return latitude.abs() <= 90 &&
        longitude.abs() <= 180 &&
        (latitude != 0 || longitude != 0); // Not exactly at 0,0
  }

  /// Get a human-readable representation
  String get displayString {
    final latDirection = latitude >= 0 ? 'N' : 'S';
    final lngDirection = longitude >= 0 ? 'E' : 'W';

    return '${latitude.abs().toStringAsFixed(4)}°$latDirection, '
        '${longitude.abs().toStringAsFixed(4)}°$lngDirection';
  }
}

/// Extension methods for LatLngBounds
extension LatLngBoundsExtension on LatLngBounds {
  /// Get the center point of the bounds
  LatLng get center {
    return LatLng(
      (northEast.latitude + southWest.latitude) / 2,
      (northEast.longitude + southWest.longitude) / 2,
    );
  }

  /// Get the width of the bounds in degrees
  double get width => (northEast.longitude - southWest.longitude).abs();

  /// Get the height of the bounds in degrees
  double get height => (northEast.latitude - southWest.latitude).abs();

  /// Check if bounds are valid
  bool get isValid {
    return northEast.latitude >= southWest.latitude &&
        northEast.longitude >= southWest.longitude &&
        northEast.latitude.abs() <= 90 &&
        southWest.latitude.abs() <= 90 &&
        northEast.longitude.abs() <= 180 &&
        southWest.longitude.abs() <= 180;
  }

  /// Expand bounds by a margin
  LatLngBounds expandBy(double margin) {
    return LatLngBounds(
      LatLng(southWest.latitude - margin, southWest.longitude - margin),
      LatLng(northEast.latitude + margin, northEast.longitude + margin),
    );
  }
}
