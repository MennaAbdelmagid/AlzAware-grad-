import 'package:flutter/material.dart';

class CaregiverAlertsNotificationsScreen extends StatefulWidget {
  const CaregiverAlertsNotificationsScreen({super.key});

  @override
  State<CaregiverAlertsNotificationsScreen> createState() =>
      _CaregiverAlertsNotificationsScreenState();
}

class _CaregiverAlertsNotificationsScreenState
    extends State<CaregiverAlertsNotificationsScreen> {
  bool medicationAlerts = true;
  bool missedAppointmentAlerts = true;
  bool behaviorChangeAlerts = false;
  bool pushNotifications = true;
  bool emailNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts & Notifications'),
      ),
      body: ListView(
        children: [
          const ListTile(
            title: Text(
              'Critical alerts',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text('Medication missed'),
            subtitle: const Text('Notify if a dose is not confirmed'),
            value: medicationAlerts,
            onChanged: (v) => setState(() => medicationAlerts = v),
          ),
          SwitchListTile(
            title: const Text('Appointment changes'),
            subtitle: const Text('Cancellations or time changes'),
            value: missedAppointmentAlerts,
            onChanged: (v) => setState(() => missedAppointmentAlerts = v),
          ),
          SwitchListTile(
            title: const Text('Unusual behavior'),
            subtitle: const Text('Wandering, agitation, or sleep issues'),
            value: behaviorChangeAlerts,
            onChanged: (v) => setState(() => behaviorChangeAlerts = v),
          ),
          const Divider(),
          const ListTile(
            title: Text(
              'Notification channels',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text('Push notifications'),
            value: pushNotifications,
            onChanged: (v) => setState(() => pushNotifications = v),
          ),
          SwitchListTile(
            title: const Text('Email updates'),
            value: emailNotifications,
            onChanged: (v) => setState(() => emailNotifications = v),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
              onPressed: () {
                // Later: save preferences to backend
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Preferences saved')),
                );
              },
              child: const Text('Save preferences'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

