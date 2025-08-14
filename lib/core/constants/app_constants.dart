import 'package:latlong2/latlong.dart';

/// Core application constants
class AppConstants {
  // App Information
  static const String appName = 'Bus Tracker';
  static const String appVersion = '1.0.0';

  // Map Configuration
  static const LatLng defaultMapCenter =
      LatLng(6.9271, 79.8612); // Colombo, Sri Lanka
  static const double defaultMapZoom = 13.0;
  static const double minMapZoom = 5.0;
  static const double maxMapZoom = 18.0;
  static const double focusedDriverZoom = 15.0;

  // Driver Status Configuration
  static const Duration driverOfflineThreshold = Duration(seconds: 30);
  static const Duration statusCheckInterval = Duration(seconds: 15);
  static const Duration reconnectionDelay = Duration(seconds: 5);

  // UI Configuration
  static const double mapMarkerSize = 40.0;
  static const double driverListPanelHeight = 200.0;
  static const Duration animationDuration = Duration(milliseconds: 300);

  // Predefined Routes
  static const List<String> predefinedRoutes = ['99', '240', 'EX01', '187'];

  // Map Tiles
  static const String mapTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String userAgentPackageName = 'com.example.passenger_app';
}
