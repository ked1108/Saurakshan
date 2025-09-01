import 'package:flutter/material.dart';

Widget valueKeyWidget(String value, String key, BuildContext context) {
  final ThemeData theme = Theme.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min, // Ensure tight layout
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        value,
        style: TextStyle(fontSize: 30.0, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 5.0), // Add vertical spacing
      Text(
        key,
        style: TextStyle(fontSize: 20.0),
      ),
    ],
  );
}
