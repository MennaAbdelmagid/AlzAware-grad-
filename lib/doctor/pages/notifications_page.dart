import 'package:flutter/material.dart';
import '../widgets/shared_widgets.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: const [
          NotificationTile(
            title: 'New lab results available',
            subtitle: 'John Doe • 08:45 AM',
          ),
          NotificationTile(
            title: 'Medication reminder missed',
            subtitle: 'Adam Smith • 08:20 AM',
          ),
          NotificationTile(
            title: 'Patient cancelled appointment',
            subtitle: 'Emily Clark • 08:10 AM',
          ),
          NotificationTile(
            title: 'New message from patient',
            subtitle: 'Michael Chen • Yesterday',
          ),
          NotificationTile(
            title: 'Follow-up visit due',
            subtitle: 'Sara Ali • 2 days ago',
          ),
        ],
      ),
    );
  }
}