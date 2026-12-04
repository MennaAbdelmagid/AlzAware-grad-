import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/models/user_session.dart';
import 'package:grad3/services/doctor_service.dart'; // Adjust path to where your deleteProfile is
import 'dart:convert';
import 'package:http/http.dart' as http;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDeleting = false;

  // --- Deactivation Logic ---
  Future<void> _handleDeactivation() async {
    // 1. Ask for confirmation
    bool confirm = await _showDeleteConfirmation();
    if (!confirm) return;

    setState(() => _isDeleting = true);

    // 2. Call your service
    bool success = await DoctorService.deleteProfile();

    if (!mounted) return;
    setState(() => _isDeleting = false);

    if (success) {
      // 3. Clear session and redirect to login
      UserSession.clear(); 
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account deactivated successfully.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to deactivate account. Please try again.')),
      );
    }
  }

  Future<bool> _showDeleteConfirmation() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Deactivate Profile?"),
            content: const Text(
                "This action is permanent. You will lose all your data and access to this account."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text("Deactivate"),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Settings"),
          backgroundColor: kTextPrimary,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.person_outline), text: "Update Profile"),
              Tab(icon: Icon(Icons.no_accounts_outlined), text: "Deactivate"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // --- Tab 1: Update Profile ---
            _buildUpdateProfileForm(),

            // --- Tab 2: Deactivate Profile ---
            _buildDeactivateTab(),
          ],
        ),
      ),
    );
  }

  // Placeholder for your Update Profile Form
  Widget _buildUpdateProfileForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
          const SizedBox(height: 20),
          TextFormField(
            initialValue: UserSession.name, // Assuming these exist in your model
            decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 15),
          TextFormField(
            initialValue: UserSession.userId,
            decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {}, // Implement update logic here
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: kTextPrimary,
            ),
            child: const Text("Save Changes"),
          )
        ],
      ),
    );
  }

  Widget _buildDeactivateTab() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.warning_amber_rounded, size: 80, color: kTextSecondary.withOpacity(0.9)),
          const SizedBox(height: 20),
          const Text(
            "Account Deactivation",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            "Once you deactivate your account, there is no going back. Please be certain.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 40),
          _isDeleting
              ? const CircularProgressIndicator()
              : ElevatedButton.icon(
                  onPressed: _handleDeactivation,
                  icon: const Icon(Icons.delete_forever),
                  label: const Text("Deactivate My Profile"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
        ],
      ),
    );
  }
}