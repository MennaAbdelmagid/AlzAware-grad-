import 'package:flutter/material.dart';

class CaregiverMedicationsScreen extends StatelessWidget {
  const CaregiverMedicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mockMedications = [
      {
        'name': 'Donepezil',
        'dose': '5 mg',
        'time': '8:00 AM',
        'notes': 'After breakfast'
      },
      {
        'name': 'Memantine',
        'dose': '10 mg',
        'time': '8:00 PM',
        'notes': 'With a glass of water'
      },
      {
        'name': 'Vitamin D',
        'dose': '1000 IU',
        'time': '12:00 PM',
        'notes': 'Optional supplement'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medications'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Later: open add/edit medication screen
        },
        icon: const Icon(Icons.add),
        label: const Text('Add medication'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: mockMedications.length,
        itemBuilder: (context, index) {
          final med = mockMedications[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.medication_outlined),
              title: Text(med['name']!),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${med['dose']} • ${med['time']}'),
                  if (med['notes']!.isNotEmpty)
                    Text(
                      med['notes']!,
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  // Later: open edit medication
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

