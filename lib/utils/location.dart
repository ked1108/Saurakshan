import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:latlong2/latlong.dart';

class SharedPrefHelper {
  static const String _mapCenterKey = 'map_center';
  static const String _mapZoomKey = 'map_zoom';

  Future<LatLng?> getMapCenter() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? centerString = prefs.getString(_mapCenterKey);
    if (centerString != null) {
      final List<double> centerValues = centerString.split(',').map((e) => double.parse(e)).toList();
      return LatLng(centerValues[0], centerValues[1]);
    }
    return null;
  }

  Future<void> setMapCenter(LatLng center) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mapCenterKey, '${center.latitude},${center.longitude}');
  }

  Future<double?> getMapZoom() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_mapZoomKey);
  }

  Future<void> setMapZoom(double zoom) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_mapZoomKey, zoom);
  }
}



class Location {
  final double latitude;
  final double longitude;

  Location(this.latitude, this.longitude);
}

Future<bool> hasStoredLocation() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.containsKey('latitude') && prefs.containsKey('longitude'); // Check for both latitude and longitude
}

Future<LocationPermission> _checkLocationPermission() async {
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  return permission;
}
Future<Position?> getCurrentLocation() async {
  LocationPermission permission = await _checkLocationPermission();
  if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);
  }
  return null;
}

Future<Location?> getLocation() async {
  final prefs = await SharedPreferences.getInstance();
  if (await hasStoredLocation()) {
    // Use stored location if available
    final latitude = prefs.getDouble('latitude');
    final longitude = prefs.getDouble('longitude');
    if (latitude != null && longitude != null) {
      return Location(latitude, longitude);
    }
  }
  // Fallback: Get current location if not stored
  try {
    final position = await getCurrentLocation();
    if (position != null) {
      // Store the newly obtained location
      await prefs.setDouble('latitude', position.latitude);
      await prefs.setDouble('longitude', position.longitude);
      return Location(position.latitude, position.longitude);
    }
  } catch (e) {
    print('Error getting location: $e');
  }
  return null;
}
