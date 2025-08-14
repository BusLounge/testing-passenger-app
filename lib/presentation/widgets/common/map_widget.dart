import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../bloc/connection/connection_bloc.dart' as connection_bloc;
import '../../../domain/entities/route_location.dart';

/// Widget that displays a map with real-time driver locations
class MapWidget extends StatefulWidget {
  const MapWidget({super.key});

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  final MapController _mapController = MapController();
  List<RouteLocation> _allLocations = [];

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Expanded(
            child: BlocListener<connection_bloc.ConnectionBloc,
                connection_bloc.ConnectionState>(
              listener: (context, state) {
                if (state is connection_bloc.ConnectionConnected) {
                  if (state.lastLocationUpdate != null) {
                    _updateLocationData(state.lastLocationUpdate!);
                  }
                }
              },
              child: BlocBuilder<connection_bloc.ConnectionBloc,
                  connection_bloc.ConnectionState>(
                builder: (context, state) {
                  if (state is connection_bloc.ConnectionConnected) {
                    return _buildInteractiveMap();
                  } else {
                    return _buildOfflineView();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          const Icon(Icons.map, color: Colors.blue),
          const SizedBox(width: 8),
          const Text(
            'Live Bus Tracking Map',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          BlocBuilder<connection_bloc.ConnectionBloc,
              connection_bloc.ConnectionState>(
            builder: (context, state) {
              if (state is connection_bloc.ConnectionConnected) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_allLocations.length} buses',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                );
              }
              return const Text(
                'Offline',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveMap() {
    // Default center (San Francisco area - you can change this)
    final center = _allLocations.isNotEmpty
        ? LatLng(_allLocations.first.latitude, _allLocations.first.longitude)
        : const LatLng(37.7749, -122.4194);

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(8),
        bottomRight: Radius.circular(8),
      ),
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 13.0,
          minZoom: 10.0,
          maxZoom: 18.0,
        ),
        children: [
          // OpenStreetMap tile layer
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.proper_arch_passenger_app',
            maxZoom: 19,
          ),
          // Markers for bus locations
          MarkerLayer(
            markers: _buildBusMarkers(),
          ),
          // Attribution
          const RichAttributionWidget(
            attributions: [
              TextSourceAttribution(
                'OpenStreetMap contributors',
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Marker> _buildBusMarkers() {
    return _allLocations.map((location) {
      return Marker(
        width: 40.0,
        height: 40.0,
        point: LatLng(location.latitude, location.longitude),
        child: GestureDetector(
          onTap: () => _showBusInfo(location),
          child: Container(
            decoration: BoxDecoration(
              color: _getRouteColor(location.routeNo),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.directions_bus,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }).toList();
  }

  Color _getRouteColor(String routeNo) {
    // Different colors for different routes
    switch (routeNo) {
      case '99':
        return Colors.red;
      case '240':
        return Colors.blue;
      case 'EX01':
        return Colors.green;
      case '187':
        return Colors.orange;
      default:
        return Colors.purple;
    }
  }

  void _showBusInfo(RouteLocation location) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.directions_bus,
                color: _getRouteColor(location.routeNo),
              ),
              const SizedBox(width: 8),
              Text('Bus ${location.routeNo}'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(Icons.person, 'Driver', location.driverName),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.location_on, 'Position',
                  '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}'),
              if (location.speed != null) ...[
                const SizedBox(height: 8),
                _buildInfoRow(Icons.speed, 'Speed',
                    '${location.speed!.toStringAsFixed(1)} km/h'),
              ],
              const SizedBox(height: 8),
              _buildInfoRow(Icons.access_time, 'Updated',
                  _formatTime(location.timestamp)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                _centerMapOnBus(location);
                Navigator.of(context).pop();
              },
              child: const Text('Center Map'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  void _centerMapOnBus(RouteLocation location) {
    _mapController.move(LatLng(location.latitude, location.longitude), 15.0);
  }

  void _updateLocationData(RouteLocation newLocation) {
    setState(() {
      // Update existing location or add new one
      final existingIndex = _allLocations.indexWhere((loc) =>
          loc.routeNo == newLocation.routeNo &&
          loc.driverId == newLocation.driverId);

      if (existingIndex != -1) {
        _allLocations[existingIndex] = newLocation;
      } else {
        _allLocations.add(newLocation);
      }

      // Keep only the last 50 locations to prevent memory issues
      if (_allLocations.length > 50) {
        _allLocations = _allLocations.take(50).toList();
      }
    });

    // Center map on first location update
    if (_allLocations.length == 1) {
      _centerMapOnBus(newLocation);
    }
  }

  Widget _buildOfflineView() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.map_outlined,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Connect to see live bus locations on map',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Tap connect to start tracking buses',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}
