import 'package:flutter/material.dart';
import 'package:saurakshan/widgets/app_bar.dart';
import 'package:saurakshan/pages/map_page.dart';
import 'package:saurakshan/pages/weather_page.dart';
import 'package:saurakshan/pages/chat_page.dart';
import 'package:saurakshan/utils/misc.dart';
import 'package:saurakshan/utils/sos.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 1;
  final List<Widget> _screens = [
    ChatScreen(),
    MapScreen(),
    WeatherScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    clearPrefs();
  }

  void _showConfirmDialog() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirmation'),
            content: const Text(
                'Are you sure you want to perform this action?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  sendSOSLocation();
                  // Perform the actual action here
                  Navigator.pop(context); // Close the dialog
                },
                child: const Text('Confirm'),
              ),
            ],
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar:const PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: CustomTopBar(
          title: "Saurakshan",
        ),
      ),
      body: _screens[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.sos),
        onPressed: (){_showConfirmDialog();},
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: theme.colorScheme.primaryContainer,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud),
            label: 'Weather',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: theme.colorScheme.primary,
        onTap: _onItemTapped,
      ),
    );
  }
}

void main() {
  runApp(const HomePage());
}
