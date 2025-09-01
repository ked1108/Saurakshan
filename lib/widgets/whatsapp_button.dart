import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class JoinWhatsAppGroupButton extends StatelessWidget {
  final String groupInviteLink;

  const JoinWhatsAppGroupButton({Key? key, required this.groupInviteLink})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100.0,
       child: ElevatedButton(
         onPressed: () async {
           final url = Uri.parse(groupInviteLink);
           if (await canLaunchUrl(url)) {
             await launchUrl(url);
           } else {
             print(url);
             ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(
                 content: Text('Could not launch WhatsApp'),
               ),
             );
           }
         },
         child: const Text('Join WhatsApp group'),
       ),
    );
  }
}