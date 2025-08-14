import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Utilities for map-related operations
class MapUtils {
  /// Calculate the center point of multiple coordinates
  static LatLng calculateCenter(List<LatLng> points) {
    if (points.isEmpty) {
      throw ArgumentError('Points list cannot be empty');
    }

    if (points.length == 1) {
      return points.first;
    }

    double totalLat = 0.0;
    double totalLng = 0.0;

    for (final point in points) {
      totalLat += point.latitude;
      totalLng += point.longitude;
    }

    return LatLng(
      totalLat / points.length,
      totalLng / points.length,
    );
  }

  /// Calculate bounds for a list of coordinates
  static LatLngBounds calculateBounds(List<LatLng> points) {
    if (points.isEmpty) {
      throw ArgumentError('Points list cannot be empty');
    }

    if (points.length == 1) {
      final point = points.first;
      // Create small bounds around single point
      return LatLngBounds(
        LatLng(point.latitude - 0.001, point.longitude - 0.001),
        LatLng(point.latitude + 0.001, point.longitude + 0.001),
      );
    }

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      minLat = minLat < point.latitude ? minLat : point.latitude;
      maxLat = maxLat > point.latitude ? maxLat : point.latitude;
      minLng = minLng < point.longitude ? minLng : point.longitude;
      maxLng = maxLng > point.longitude ? maxLng : point.longitude;
    }

    return LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );
  }

  /// Calculate distance between two points in kilometers
  static double calculateDistance(LatLng point1, LatLng point2) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Kilometer, point1, point2);
  }

  /// Check if a point is within a certain radius of another point
  static bool isWithinRadius(LatLng center, LatLng point, double radiusInKm) {
    return calculateDistance(center, point) <= radiusInKm;
  }

  /// Format coordinates for display
  static String formatCoordinate(double coordinate, {int decimals = 4}) {
    return coordinate.toStringAsFixed(decimals);
  }

  /// Format coordinates pair for display
  static String formatCoordinates(LatLng coordinates, {int decimals = 4}) {
    return '${formatCoordinate(coordinates.latitude, decimals: decimals)}, '
        '${formatCoordinate(coordinates.longitude, decimals: decimals)}';
  }

  /// Create a CameraFit for bounds with padding
  static CameraFit createBoundsFit({
    required LatLngBounds bounds,
    EdgeInsets padding = const EdgeInsets.all(50.0),
    double? maxZoom,
  }) {
    return CameraFit.bounds(
      bounds: bounds,
      padding: padding,
      maxZoom: maxZoom,
    );
  }
}
