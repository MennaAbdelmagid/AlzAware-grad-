import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/models/patient_model.dart';
import 'package:grad3/models/user_session.dart';
import 'package:grad3/patient/profile.dart';
import 'package:grad3/patient/settings/settings.dart';
import 'package:grad3/services/patient_service.dart';
import 'package:grad3/signUp/signUpAs.dart';
import 'package:grad3/patient/calender.dart';
import 'package:grad3/patient/chat_screen.dart';
import 'package:grad3/patient/emergency_page.dart';
import 'package:grad3/patient/games.dart';
import 'package:grad3/patient/to_do.dart';
import 'package:grad3/to_do_list_screen.dart';
import 'MedicineList.dart';

class HomePatient extends StatefulWidget {
  final Patient patient;
  const HomePatient({super.key, required this.patient});
  

  @override
  State<HomePatient> createState() => _HomePatientState();
}

class _HomePatientState extends State<HomePatient> {
  late Patient patient;


  @override
  void initState() {
    super.initState();
    patient = widget.patient;
  }


  @override
  Widget build(BuildContext context) {

    // Grid items
    final items = [
      _GridItem(Icons.checklist, "Reminders", kTextPrimary, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => TodoListScreen(role: 'patient', patientId: patient.patientId!),));
      }),
      _GridItem(Icons.medication, "Medications", kTextPrimary, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => MedicineListPage()));
      }),
      _GridItem(Icons.calendar_today, "Calendar", kTextPrimary, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => CalendarPage()));
      }),
      _GridItem(Icons.location_on, "Where to go", kTextPrimary, () {}),
      _GridItem(Icons.casino, "Games", kTextPrimary, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => MemoryGamesScreen()));
      }),
      _GridItem(Icons.image, "Memories", kTextPrimary, () {}),
      _GridItem(Icons.chat_bubble, "Chatbot", kTextPrimary, () {
        if (UserSession.token != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChatScreen(token: UserSession.token!)),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("Authentication token not found. Please sign in again.")));
        }
      }),
      _GridItem(Icons.emergency, "Emergency Call", Colors.redAccent, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => EmergencyPage()));
      }),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.person_outline, size: 28, color: Colors.white,),
            const SizedBox(width: 10),
            Text('Welcome, ${patient.name}',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: kTextPrimary,
      ),
      drawer: _buildDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child:GridView.builder(
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,       // 2 columns
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,   // adjust for taller or shorter items
          ),
          itemBuilder: (context, index) {
            return _buildGridButton(items[index]);
          },
        ),
      ),
    );
  }

  // -------------------- DRAWER --------------------
  Drawer _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
  decoration: const BoxDecoration(color: kTextPrimary),
  child: Row(
    children: [
      const CircleAvatar(
        radius: 30,
        backgroundColor: Colors.white,
        child: Icon(Icons.person, size: 32, color: kTextSecondary),
      ),
      const SizedBox(width: 15),
      Text(
        patient.name,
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
  leading: const Icon(Icons.people),
  title: const Text("Profile"),
  onTap: () {
    
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PatientProfileScreen(patient: patient),
        ),
      );
  },
),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(patient: patient),
                  ),
                );
              },
            ),
            const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Sign out"),
                  content: const Text("Are you sure you want to sign out?"),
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
                          MaterialPageRoute(builder: (_) => const SignUpAsPage()),
                          (route) => false,
                        );
                      },
                      child: const Text("Sign out", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // -------------------- GRID BUTTON --------------------
  Widget _buildGridButton(_GridItem item) {
    return InkWell(
      onTap: item.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: item.color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: Colors.white, size: 40),
            const SizedBox(height: 8),
            Text(
              item.text,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------- GRID ITEM MODEL --------------------
class _GridItem {
  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback onTap;

  _GridItem(this.icon, this.text, this.color, this.onTap);
}
