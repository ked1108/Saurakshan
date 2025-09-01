import 'package:saurakshan/utils/location.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

Future<void> sendSOSLocation() async {
  final position = await getCurrentLocation();
  var latitude, longitude;
  if(position != null) {
    latitude = position.latitude;
    longitude = position.longitude;
  }
  final url = Uri.parse('http://192.168.247.239:8001/sos?lat=$latitude&long=$longitude'); // Construct URL with parameters
  final response = await http.get(url);

  if (response.statusCode == 200) {
    print('SOS location sent successfully!');
  } else {
    print('Error sending SOS location: ${response.statusCode}');
  }
}
