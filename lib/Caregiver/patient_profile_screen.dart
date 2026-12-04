import 'package:flutter/material.dart';
import 'package:grad3/models/user_session.dart';
import 'package:grad3/to_do_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad3/Caregiver/gps_screen.dart';

class CaregiverPatientProfileScreen extends StatefulWidget {
  final Map<String, dynamic> patient;
  const CaregiverPatientProfileScreen({super.key, required this.patient});

  @override
  State<CaregiverPatientProfileScreen> createState() =>
      _CaregiverPatientProfileScreenState();
}

class _CaregiverPatientProfileScreenState
    extends State<CaregiverPatientProfileScreen> {
  final _notesController = TextEditingController();
  bool _isSaving = false;

  String get _patientId =>
      (widget.patient['patient_id'] ?? widget.patient['id'] ?? '').toString();

  String get _notesKey {
    final caregiverId = UserSession.userId ?? 'caregiver';
    return 'caregiver_notes_${caregiverId}_$_patientId';
  }

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_notesKey) ?? '';
    if (!mounted) return;
    setState(() {
      _notesController.text = saved;
    });
  }

  Future<void> _saveNotes() async {
    setState(() => _isSaving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_notesKey, _notesController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notes saved')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final patientName = (widget.patient['name'] ?? 'Unknown').toString();
    final email = (widget.patient['email'] ?? '').toString();
    final gender = (widget.patient['gender'] ?? '').toString();
    final age = widget.patient['age'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 32,
                  child: Icon(Icons.person, size: 32),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patientName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      [
                        if (age != null) 'Age $age',
                        if (gender.isNotEmpty) gender,
                      ].join(' • '),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Key Information',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Email'),
                subtitle: Text(email.isEmpty ? '—' : email),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Gender'),
                subtitle: Text(gender.isEmpty ? '—' : gender),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_hospital),
                title: const Text('Age'),
                subtitle: Text(age == null ? '—' : age.toString()),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.checklist_outlined),
                title: const Text('Shared To‑Do List'),
                subtitle: const Text('View & manage tasks with this patient'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _patientId.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TodoListScreen(
                              patientId: _patientId,
                              role: 'caregiver',
                            ),
                          ),
                        );
                      },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('GPS Tracking'),
                subtitle: const Text('Track patient real-time location'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _patientId.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GpsScreen(
                              patientId: _patientId,
                            ),
                          ),
                        );
                      },
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Caregiver Notes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: 'Write notes about this patient...',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveNotes,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(_isSaving ? 'Saving...' : 'Save Notes'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

