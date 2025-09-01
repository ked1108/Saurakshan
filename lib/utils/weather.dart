import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saurakshan/utils/location.dart';

// Replace with your actual AccuWeather API key
const String apiKey = '7YDbnzzGR0LdpaZmeoVSuM84szP3nllX';

Future<Map<String, dynamic>?> getLocationKey(String latitude, String longitude) async {
  final url = Uri.parse(
      'http://dataservice.accuweather.com/locations/v1/cities/geoposition/search'
          '?apikey=$apiKey'
          '&q=$latitude,$longitude'
          '&toplevel=true');

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = json.decode(response.body) as Map<String, dynamic>;
    if (data.isNotEmpty) {
      // print(data[1]);
      // Assuming the first location in the response is the desired one
      return data as Map<String, dynamic>;
    } else {
      print('No location found for provided coordinates.');
      return null;
    }
  } else {
    print('Error: ${response.statusCode}');
    return null;
  }
}

Future<Map<String, dynamic>?> getTodaysForecast() async {
  // Check for cached data first
  final prefs = await SharedPreferences.getInstance();
  final cachedDate = prefs.getString('weather_cache_date');
  final cachedLocationKey = prefs.getString('weather_cache_locationkey');
  final cachedWeatherData = prefs.getString('weather_cache_data');

  DateTime? cachedDateObject;
  if (cachedDate != null) {
    cachedDateObject = DateTime.parse(cachedDate);
  }

  if (cachedLocationKey != null &&
      cachedWeatherData != null &&
      cachedDateObject != null &&
      cachedDateObject.difference(DateTime.now()).inDays == 0) {
    // Use cached data if available and not expired
    print('Using cached weather data.');
    return json.decode(cachedWeatherData);
  }

  // Fetch fresh data if cache doesn't exist or is expired
  final location = await getLocation(); // Assuming getLocation fetches current location

  if (location == null) {
    print('Error: Could not retrieve current location.');
    return null;
  }

  final latitude = location.latitude.toString(); // Convert to string for URL construction
  final longitude = location.longitude.toString();

  // 2. Call getLocationKey with retrieved coordinates
  final locationData = await getLocationKey(latitude, longitude);

  if (locationData == null) {
    print('Error: Could not retrieve location key.');
    return null;
  }

  final locationKey = locationData['Key'];

  // 2. Construct forecast URL
  final url = Uri.parse(
      'http://dataservice.accuweather.com/forecasts/v1/daily/1day/$locationKey'
          '?apikey=$apiKey'
          '&metric=true'
          '&details=true');

  // 3. Send GET request
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = json.decode(response.body) as Map<String, dynamic>;

    // Save fresh data to cache
    final now = DateTime.now();
    await prefs.setString('weather_cache_date', now.toString());
    await prefs.setString('weather_cache_locationkey', locationKey);
    await prefs.setString('weather_cache_data', json.encode(data));

    return data;
  } else {
    print('Error: ${response.statusCode}');
    return null;
  }
}
