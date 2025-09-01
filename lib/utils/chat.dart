import 'package:http/http.dart' as http;
import 'dart:convert';

Future<Map<String, dynamic>> getData() async {
  try {
    final response = await http.get(
      Uri.parse('http://192.168.247.239:8001/data'),
    );

    if (response.statusCode == 200) {
      // Parse the JSON response
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch data: ${response.statusCode}');
    }
  } catch (error) {
    throw Exception('Error fetching data: $error');
  }
}