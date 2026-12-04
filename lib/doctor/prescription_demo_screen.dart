import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/services/doctor_service.dart';

class PrescriptionDemoScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const PrescriptionDemoScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<PrescriptionDemoScreen> createState() => _PrescriptionDemoScreenState();
}

class _PrescriptionDemoScreenState extends State<PrescriptionDemoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _medicineIdController = TextEditingController();
  final _scheduleController = TextEditingController(text: '08:30');
  final _notesController = TextEditingController();

  bool _isSubmitting = false;
  String _selectedLevel = 'No_Disease';

  @override
  void dispose() {
    _medicineIdController.dispose();
    _scheduleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitPrescription() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await DoctorService.sendPrescription(
        patientId: widget.patientId, // Using ID passed from constructor
        medicineId: int.parse(_medicineIdController.text.trim()),
        scheduleTime: _scheduleController.text.trim(),
        alzhiemerLevel: _selectedLevel,
        notes: _notesController.text.trim(),
      );
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prescription sent successfully')),
      );
      
      // Return to history screen after success
      Navigator.pop(context); 
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send prescription: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New for ${widget.patientName}'),
        backgroundColor: kTextPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Visual indicator of which patient we are prescribing for
              Card(
                color: kSecondary,
                child: ListTile(
                  leading: const Icon(Icons.person, color: kTextSecondary),
                  title: Text(widget.patientName),
                  subtitle: Text("Patient ID: ${widget.patientId}"),
                ),
              ),
              const SizedBox(height: 20),
              
              TextFormField(
                controller: _medicineIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Medicine ID',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Required';
                  if (int.tryParse(value.trim()) == null) return 'Must be a number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _scheduleController,
                decoration: const InputDecoration(
                  labelText: 'Schedule time (HH:mm)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.access_time),
                ),
                validator: (value) {
                  final v = value?.trim() ?? '';
                  final valid = RegExp(r'^\d{2}:\d{2}$').hasMatch(v);
                  if (!valid) return 'Use HH:mm (e.g. 08:30)';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedLevel,
                decoration: const InputDecoration(
                  labelText: 'Alzheimer level',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'No_Disease', child: Text('No Disease')),
                  DropdownMenuItem(value: 'Mild_to_Moderate', child: Text('Mild to Moderate')),
                  DropdownMenuItem(value: 'Moderate_to_Severe', child: Text('Moderate to Severe')),
                ],
                onChanged: (value) => setState(() => _selectedLevel = value!),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
                minLines: 3,
                maxLines: 5,
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Notes are required' : null,
              ),
              const SizedBox(height: 24),
              
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isSubmitting ? null : _submitPrescription,
                  icon: _isSubmitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.send),
                  label: Text(_isSubmitting ? 'Sending...' : 'Send Prescription'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}