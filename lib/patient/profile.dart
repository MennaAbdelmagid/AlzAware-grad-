import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grad3/patient/settings/edit_profile.dart';
import 'package:grad3/services/patient_service.dart';
import 'package:grad3/models/user_session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/patient_model.dart';

class PatientProfileScreen extends StatefulWidget {
  final Patient patient;
  const PatientProfileScreen({super.key, required this.patient});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  late Patient patient;
  bool isLoading = false;
  String? errorMessage;
  String? _profileImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    patient = widget.patient;
    if (UserSession.token != null && UserSession.token!.isNotEmpty) {
      isLoading = true;
    }
    _loadSavedProfileImage();
    _loadProfileFromApi();
  }

  /// Fills doctor / caregiver IDs and other fields from `GET /patient/profile`.
  Future<void> _loadProfileFromApi() async {
    if (UserSession.token == null || UserSession.token!.isEmpty) return;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final fetched = await PatientService.getPatientProfile();
      if (!mounted) return;
      setState(() {
        patient = fetched;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadSavedProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'patient_profile_image_${patient.email}';
    final savedPath = prefs.getString(key);
    if (!mounted) return;
    setState(() {
      _profileImagePath = savedPath;
    });
  }

  Future<void> _pickProfileImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;
      final prefs = await SharedPreferences.getInstance();
      final key = 'patient_profile_image_${patient.email}';
      await prefs.setString(key, pickedFile.path);
      if (!mounted) return;
      setState(() {
        _profileImagePath = pickedFile.path;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not pick image from gallery')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kTextPrimary,
        title: const Text(
          "Patient Profile",
          style: TextStyle(color: kPrimary),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: kPrimary),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UpdateProfileScreen(patient: patient),
                ),
              );

              if (result != null && result is Patient) {
                setState(() {
                  patient = result;
                });
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : (errorMessage != null
              ? Center(child: Text(errorMessage!))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView(
                    children: [
                      // Stack(
                      //   alignment: Alignment.bottomRight,
                      //   children: [
                      //     CircleAvatar(
                      //       radius: 50,
                      //       backgroundColor: kPrimary,
                      //       backgroundImage: (_profileImagePath != null &&
                      //               _profileImagePath!.isNotEmpty &&
                      //               File(_profileImagePath!).existsSync())
                      //           ? FileImage(File(_profileImagePath!))
                      //           : null,
                      //       child: (_profileImagePath == null ||
                      //               _profileImagePath!.isEmpty ||
                      //               !File(_profileImagePath!).existsSync())
                      //           ? Text(
                      //               patient.name.substring(0, 1).toUpperCase(),
                      //               style: const TextStyle(
                      //                   fontSize: 40, color: kTextPrimary),
                      //             )
                      //           : null,
                      //     ),
                      //     CircleAvatar(
                      //       radius: 18,
                      //       backgroundColor: kTextPrimary,
                      //       child: IconButton(
                      //         padding: EdgeInsets.zero,
                      //         iconSize: 18,
                      //         onPressed: _pickProfileImage,
                      //         icon: const Icon(Icons.photo, color: kPrimary),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      // const SizedBox(height: 20),
                      buildProfileTile("Name", patient.name),
                      buildProfileTile("Email", patient.email),
                      buildProfileTile("Phone", patient.phone),
                      buildProfileTile("Age", patient.age.toString()),
                      buildProfileTile("Gender", patient.gender),
                      buildProfileTile("City", patient.city),
                      buildProfileTile(
                        "Doctor ID",
                        (patient.doctorId == null || patient.doctorId!.isEmpty)
                            ? "Not assigned"
                            : patient.doctorId!,
                      ),
                      buildProfileTile(
                        "Caregiver ID",
                        (patient.caregiverId == null || patient.caregiverId!.isEmpty)
                            ? "Not assigned"
                            : patient.caregiverId!,
                      ),
                      buildProfileTile(
                        "Chronic Diseases",
                        patient.chronicDiseases.isEmpty
                            ? "None"
                            : patient.chronicDiseases,
                      ),
                    ],
                  ),
                )),
    );
  }

  Widget buildProfileTile(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: kTextPrimary,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(color: kTextPrimary),
        ),
      ),
    );
  }
}
