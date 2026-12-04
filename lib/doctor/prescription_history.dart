import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/doctor/prescription_demo_screen.dart';

class PrescriptionHistoryScreen extends StatelessWidget {
  final String patientName;
  final String patientId; // Added patientId
  final List<dynamic> history;

  const PrescriptionHistoryScreen({
    Key? key,
    required this.patientName,
    required this.patientId, // Receive this from the patient list
    required this.history,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("$patientName's History"),
        backgroundColor: kTextPrimary,
      ),
      // --- Added Floating Action Button ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PrescriptionDemoScreen(
                patientId: patientId,
                patientName: patientName,
              ),
            ),
          );
        },
        label: const Text("Add Prescription"),
        icon: const Icon(Icons.add),
        backgroundColor: kTextPrimary,
      ),
      body: history.isEmpty
          ? const Center(child: Text("No previous prescriptions found."))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(
                      item['medicine_name'] ?? 'Unknown Medicine',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        _buildDetailRow("Time:", "${item['schedule_time']}"),
                        _buildDetailRow("Level:", "${item['alzhiemer_level']}"),
                        if (item['notes'] != null) 
                          _buildDetailRow("Notes:", "${item['notes']}"),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 13),
          children: [
            TextSpan(text: "$label ", style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}