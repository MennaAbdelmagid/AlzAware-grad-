import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/Caregiver/to_do_screen.dart';
import 'package:grad3/models/user_session.dart';
import 'package:grad3/patient/settings/settings.dart';
import 'package:grad3/signUp/signUpAs.dart';
import 'package:grad3/Caregiver/alerts_notifications_screen.dart';
import 'package:grad3/Caregiver/caregiver_settings_screen.dart';
import 'package:grad3/Caregiver/flash_cards_screen.dart';
import 'package:grad3/Caregiver/medications_screen.dart';
import 'package:grad3/Caregiver/patient_profile_screen.dart';
import 'package:grad3/Caregiver/gps_screen.dart';
import 'package:grad3/Caregiver/upload_page.dart';

class HomeCaregiver extends StatefulWidget {
  const HomeCaregiver({Key? key}) : super(key: key);

  @override
  State<HomeCaregiver> createState() => _HomeCaregiverState();
}

class _HomeCaregiverState extends State<HomeCaregiver> {
  @override
  Widget build(BuildContext context) {
    final caregiverName = UserSession.name ?? "Caregiver";

    final patients = UserSession.caregiverPatients;

    String _patientSubtitle(Map<String, dynamic> p) {
      final email = (p['email'] ?? '').toString();
      final g = (p['gender'] ?? '').toString();
      final a = p['age'];
      final bits = <String>[];
      if (g.isNotEmpty) bits.add(g);
      if (a != null) bits.add('age $a');
      if (email.isNotEmpty) bits.add(email);
      return bits.isEmpty ? 'Patient' : bits.join(' · ');
    }

    return Scaffold(
      backgroundColor: kPrimary,

      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: kTextPrimary),
        title: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: kTextPrimary,
              child: Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Text(
              caregiverName,
              style: const TextStyle(
                color: kTextPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),

      // ================= DRAWER =================
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: kTextPrimary,
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child:
                        Icon(Icons.person, size: 32, color: kTextPrimary),
                  ),
                  const SizedBox(width: 15),
                  Text(
                    caregiverName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active),
              title: const Text("Notifications"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const CaregiverAlertsNotificationsScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CaregiverSettingsScreen(),
                  ),
                );
              },
            ),

            const Spacer(),

            // -------- LOGOUT --------
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                "Logout",
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Sign out"),
                    content: const Text(
                      "Are you sure you want to sign out?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () {
                          UserSession.clear();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignUpAsPage(),
                            ),
                            (route) => false,
                          );
                        },
                        child: const Text(
                          "Sign out",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),

      // ================= BODY =================
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Patients Overview",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            // -------- PATIENT CARDS --------
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: patients.length,
                itemBuilder: (context, index) {
                  final patient = patients[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CaregiverPatientProfileScreen(patient: patient),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.only(right: 12),
                        color: Colors.grey.shade100,
                        child: Container(
                          width: 180,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const CircleAvatar(
                                backgroundColor: kTextPrimary,
                                child: Icon(Icons.person, color: Colors.white),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                (patient["name"] ?? "Unknown").toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _patientSubtitle(patient),
                              style: TextStyle(
                                color: kTextSecondary.withOpacity(0.85),
                              ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            // -------- DASHBOARD CARDS --------
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  _DashboardCard(
                    icon: Icons.calendar_today,
                    title: "My To Do List",
                    subtitle: "Caregiver tasks & reminders",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CaregiverTodoScreen(),
                        ),
                      );
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.medication_outlined,
                    title: "Medications",
                    subtitle: "Schedule & doses",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CaregiverMedicationsScreen(),
                        ),
                      );
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.chat_bubble_outline,
                    title: "Flash Cards",
                    subtitle: "Stay in touch",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FlashCardsScreen(),
                        ),
                      );
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.notifications_active,
                    title: "Alerts",
                    subtitle: "Critical updates",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const CaregiverAlertsNotificationsScreen(),
                        ),
                      );
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.cloud_upload_outlined,
                    title: "Upload & Train",
                    subtitle: "Add photos & retrain model",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UploadPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= DASHBOARD CARD =================
class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 32,
                color: kTextPrimary,
              ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: kTextSecondary.withOpacity(0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
