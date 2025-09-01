import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:saurakshan/utils/chat.dart';
import 'package:saurakshan/widgets/whatsapp_button.dart';


class ChatScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChatListView(),
    );
  }
}


class ChatListView extends StatefulWidget {
  @override
  State<ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<ChatListView> {
  late Future<Map<String, dynamic>> _data;

  @override
  void initState() {
    super.initState();
    _data = getData(); // Call the getData function here
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!;
        final zones = data['zones'] as List<dynamic>; // Cast zones as List<dynamic>

        return ListView.builder(
          itemCount: zones.length,
          itemBuilder: (context, index) {
            final zone = zones[index] as Map<String, dynamic>; // Cast zone as Map

            return Padding(
              padding: EdgeInsets.all(8.0),
              child: ListTile(
                leading: Icon(Icons.message, size: 56.0),
                title: Text(zone['zone'] as String),
                subtitle: JoinWhatsAppGroupButton(groupInviteLink:zone['groupUrl'] as String),
              ),
            );
          },
        );
      },
    );
  }
}