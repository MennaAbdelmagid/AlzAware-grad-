import 'package:flutter/material.dart';
import '../app_theme.dart';

class MedicationsGuidePage extends StatelessWidget {
  const MedicationsGuidePage({super.key});

  static final List<Map<String, dynamic>> _medications = [
    {
      'name': 'Donepezil',
      'uses': 'Mild to moderate Alzheimer\'s disease symptoms.',
      'avoidWith':
          'Use with caution with NSAIDs (risk of GI bleed). Avoid in severe heart block.',
    },
    {
      'name': 'Memantine',
      'uses': 'Moderate to severe Alzheimer\'s disease.',
      'avoidWith':
          'Use carefully with other NMDA antagonists. Adjust dose in severe renal impairment.',
    },
    {
      'name': 'Rivastigmine',
      'uses': 'Mild to moderate dementia (Alzheimer\'s or Parkinson\'s related).',
      'avoidWith':
          'Avoid combining with other cholinesterase inhibitors. Caution in patients with peptic ulcer or asthma/COPD.',
    },
    {
      'name': 'Beta-blocker',
      'uses': 'Ischemic heart disease, arrhythmias, hypertension.',
      'avoidWith':
          'Avoid in severe asthma, severe bradycardia, or decompensated heart failure.',
    },
    {
      'name': 'ACE inhibitor',
      'uses': 'Hypertension, heart failure, diabetic nephropathy.',
      'avoidWith':
          'Avoid with pregnancy, history of angioedema, and double RAAS blockade (ACEi + ARB + Aliskiren).',
    },
  ];

  @override
  Widget build(BuildContext context) {
    const background = Colors.white;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Medications Guide',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _medications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final med = _medications[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.medication_outlined,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        med['name'].toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Uses',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  med['uses'].toString(),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Avoid / Use with caution',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  med['avoidWith'].toString(),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

