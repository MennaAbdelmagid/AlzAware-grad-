import 'package:flutter/material.dart';
import 'package:grad3/models/patient_model.dart';
import 'package:grad3/models/user_session.dart';
import 'package:grad3/patient/settings/change_password.dart';
import 'package:grad3/patient/settings/edit_profile.dart';
import 'package:grad3/services/patient_service.dart';
import 'package:grad3/signUp/signUpAs.dart';

class SettingsScreen extends StatelessWidget {
  final Patient patient;
  const SettingsScreen({Key? key, required this.patient}) : super(key: key);

// This function shows a confirmation dialog before deleting the account
Future<void> _confirmDelete(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Deactivate Account'),
      content: const Text('Are you sure you want to deactivate your account? This action cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Deactivate'),
        ),
      ],
    ),
  );

  if (result == true) {
    _deleteAccount(context);
  }
}
//deactivates the account
Future<void> _deleteAccount(BuildContext context) async {

showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const Center(child: CircularProgressIndicator()),
  );

  final success = await PatientService.deleteProfile();

  if (Navigator.canPop(context)) Navigator.pop(context);

  if (success) {
    UserSession.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account deactivated successfully')),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const SignUpAsPage()),
      (route) => false,
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Failed to deactivate account. Please try again.'),
        backgroundColor: Colors.red,
      ),
    );
  }
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Change Password'),
            onTap: () {
              // Navigate to Change Password screen
              Navigator.push(context, MaterialPageRoute(builder: (context) => ChangePasswordScreen()));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Update Profile Data'),
            onTap: () async {
              final updated = await Navigator.push(context, MaterialPageRoute(builder: (context) => UpdateProfileScreen(patient: patient)));
              if (updated != null && updated is Patient) {
                Navigator.pop(context, updated); // Return the updated patient to the previous screen
              }
            },
          ),
          const Divider(),
ListTile(
  leading: const Icon(Icons.delete, color: Colors.red),
  title: const Text(
    'Deactivate Account',
    style: TextStyle(color: Colors.red),
  ),
  onTap: () => _confirmDelete(context), // call your delete flow
),

        ],
      ),
    );
  }
}
