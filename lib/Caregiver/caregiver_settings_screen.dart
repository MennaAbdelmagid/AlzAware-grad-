import 'package:flutter/material.dart';

class CaregiverSettingsScreen extends StatelessWidget {
  const CaregiverSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Caregiver Settings'),
      ),
      body: ListView(
        children: [
          const ListTile(
            title: Text(
              'Account',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            subtitle: const Text('Name, contact info'),
            onTap: () {
              // Later: open profile settings
            },
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Change password'),
            onTap: () {
              // Later: open change password flow
            },
          ),
          const Divider(),
          const ListTile(
            title: Text(
              'App preferences',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: false,
            onChanged: (v) {
              // Later: toggle theme
            },
          ),
          SwitchListTile(
            title: const Text('Larger text'),
            value: true,
            onChanged: (v) {
              // Later: integrate with font size provider
            },
          ),
          const Divider(),
          const ListTile(
            title: Text(
              'Privacy',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.shield),
            title: const Text('Data & privacy'),
            subtitle: const Text('How we handle caregiver and patient data'),
            onTap: () {},
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

