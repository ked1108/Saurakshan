import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

String formatTime(String utcDateTimeString) {
  // Parse the datetime string in UTC time zone
  final utcDateTime = DateTime.parse(utcDateTimeString).toUtc();

  // Create a location object for Asia/Kolkata time zone
  final localTime = utcDateTime.add(const Duration(hours: 5, minutes: 30));

  // Convert to Asia/Kolkata time zone
  // final kolkataDateTime = utcDateTime.toLocal();

  // Format the time portion (hours:minutes) in 24-hour clock
  final timeFormatter = DateFormat('HH:mm');
  return timeFormatter.format(localTime);
}

Future<void> clearPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  prefs.remove('map_center');
  prefs.remove('map_zoom');
  prefs.remove('latitude');
  prefs.remove('longitude');
}
