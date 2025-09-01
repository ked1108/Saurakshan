
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:saurakshan/utils/location.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:saurakshan/utils/markers.dart';


List<Marker> _createMarkers(List<Map<String, dynamic>> markerData) {
  print(markerData);
  return markerData.map((marker) => Marker(
    point: LatLng(marker['latitude'], marker['longitude']),
    width: 200,
    height: 200,
    child: Icon(Icons.location_on_sharp),
  )).toList();
}

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final mapController = MapController();
  final SharedPrefHelper _prefsHelper = SharedPrefHelper();
  late Future<Location?> locationFuture;
  LatLng? _savedCenter;
  double? _savedZoom;
  Future<List<Map<String, dynamic>>>? markerDataFuture; // Future for marker data

  @override
  void initState() {
    super.initState();
    locationFuture = getLocation(); // Fetch location on initState
    _loadMapState(); // Load saved state on initState
  }

  Future<void> _loadMapState() async {
    _savedCenter = await _prefsHelper.getMapCenter();
    _savedZoom = await _prefsHelper.getMapZoom();
  }

  void _saveMapState(LatLng center, double zoom) async {
    await _prefsHelper.setMapCenter(center);
    await _prefsHelper.setMapZoom(zoom);
  }

  void _moveMapToLocation(LatLng location) async {
    mapController.move(location, 18); // Move the map using MapController
    _saveMapState(location, 18); // Save updated state
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FutureBuilder<Location?>(
            future: locationFuture,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final location = snapshot.data!;
                return FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCenter: _savedCenter ?? LatLng(location.latitude, location.longitude),
                    initialZoom: _savedZoom ?? 18, // Use saved zoom if available
                    onPositionChanged: (mapPosition, hasGesture) {
                      // Capture map state changes on user interaction
                      final center = mapPosition.center;
                      final zoom = mapPosition.zoom;
                      _saveMapState(center!, zoom!);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.app',
                    ),
                    CurrentLocationLayer(),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: markerDataFuture,
                      builder: (context, markerSnapshot) {
                        if (markerSnapshot.hasData) {
                          final markers = _createMarkers(markerSnapshot.data!);
                          return MarkerLayer(markers: markers);
                        } else if (markerSnapshot.hasError) {
                          // Handle marker data fetch error
                          return Text('Error: ${markerSnapshot.error}');
                        }
                        return Container(); // Or display a loading indicator
                      },
                    ),
                  ],
                );
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              // Display a loading indicator while waiting
              return const Center(child: CircularProgressIndicator());
            },
          ),
          Positioned(
            bottom: 80,
            right: 15,
            child: FloatingActionButton(
              onPressed: () async {
                final currentLocation = await getLocation();
                if (currentLocation != null) {
                  _moveMapToLocation(LatLng(currentLocation.latitude, currentLocation.longitude));
                } else {
                  // Handle location retrieval error
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to get current location')),
                  );
                }
              },
              child: Icon(Icons.my_location),
          ),
          )
        ],
      ),
    );
  }
}
