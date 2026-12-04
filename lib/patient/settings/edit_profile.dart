import 'package:flutter/material.dart';
import 'package:grad3/models/patient_model.dart';
import 'package:grad3/services/patient_service.dart';

class UpdateProfileScreen extends StatefulWidget {
  final Patient patient;

  const UpdateProfileScreen({Key? key, required this.patient}) : super(key: key);

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _genderController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;
  late TextEditingController _hospitalAddressController;
  late TextEditingController _chronicDiseasesController;

  @override
  void initState() {
    super.initState();
    final patient = widget.patient;

    _nameController = TextEditingController(text: patient.name);
    _ageController = TextEditingController(text: patient.age.toString());
    _genderController = TextEditingController(text: patient.gender);
    _phoneController = TextEditingController(text: patient.phone);
    _emailController = TextEditingController(text: patient.email);
    _cityController = TextEditingController(text: patient.city);
    _addressController = TextEditingController(text: patient.address);
    _hospitalAddressController = TextEditingController(text: patient.hospitalAddress);
    _chronicDiseasesController = TextEditingController(text: patient.chronicDiseases);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _hospitalAddressController.dispose();
    _chronicDiseasesController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => _isLoading = true);

  final updatedPatient = Patient(
    name: _nameController.text.trim(),
    patientId: widget.patient.patientId, // Keep the same ID
    age: int.tryParse(_ageController.text.trim()) ?? 0,
    email: _emailController.text.trim(),
    gender: _genderController.text.trim(),
    phone: _phoneController.text.trim(),
    city: _cityController.text.trim(),
    address: _addressController.text.trim(),
    hospitalAddress: _hospitalAddressController.text.trim(),
    chronicDiseases: _chronicDiseasesController.text.trim(),
    password: widget.patient.password,
    doctorId: widget.patient.doctorId,
    caregiverId: widget.patient.caregiverId,
  );

  final error = await PatientService.updateProfile(updatedPatient);

  // CRITICAL: Check if the user is still on this screen before updating UI
  if (!mounted) return;

  setState(() => _isLoading = false);

  if (error == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );

    Navigator.pop(context, updatedPatient);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextFormField(controller: _ageController, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
              TextFormField(controller: _genderController, decoration: const InputDecoration(labelText: 'Gender')),
              TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone'), keyboardType: TextInputType.phone),
              TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
              TextFormField(controller: _cityController, decoration: const InputDecoration(labelText: 'City')),
              TextFormField(controller: _addressController, decoration: const InputDecoration(labelText: 'Address')),
              TextFormField(controller: _hospitalAddressController, decoration: const InputDecoration(labelText: 'Hospital Address')),
              TextFormField(controller: _chronicDiseasesController, decoration: const InputDecoration(labelText: 'Chronic Diseases')),
              const SizedBox(height: 20),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(onPressed: _updateProfile, child: const Text('Update Profile')),
            ],
          ),
        ),
      ),
    );
  }
}
