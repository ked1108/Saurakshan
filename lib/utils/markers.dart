import 'package:flutter/material.dart';
import 'dart:convert';

Future<List<Map<String, dynamic>>> _parseMarkers(BuildContext context) async {
  final String response = await DefaultAssetBundle.of(context).loadString('assets/sample_markers.json');
  print(response);
  return jsonDecode(response) as List<Map<String, dynamic>>;
}
