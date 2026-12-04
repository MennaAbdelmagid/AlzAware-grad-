import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/services/patient_service.dart';

class MedicineListPage extends StatefulWidget {
  const MedicineListPage({super.key});

  @override
  State<MedicineListPage> createState() => _MedicineListPageState();
}

class _MedicineListPageState extends State<MedicineListPage> {
  List<Map<String, dynamic>> prescriptions = [];
  bool isLoading = true;
  String? errorText;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadPrescriptions();
    });
  }

  Future<void> _loadPrescriptions() async {
    setState(() {
      isLoading = true;
      errorText = null;
    });

    try {
      final result = await PatientService.fetchPrescriptions();
      if (!mounted) return;
      setState(() {
        prescriptions = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorText = e.toString();
        isLoading = false;
      });
    }
  }

  String _firstNonEmpty(Map<String, dynamic> item, List<String> keys,
      {String fallback = ''}) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: kPrimary,
      appBar: AppBar(
        backgroundColor: kTextPrimary,
        centerTitle: true,
        elevation: 0,
        title: Text(
          'My Medicines',
          style: TextStyle(color: kPrimary, fontSize: 24),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: kPrimary),
            onPressed: _loadPrescriptions,
          ),
        ],
      ),
      body: errorText != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.redAccent, size: 56),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load prescriptions',
                      style: TextStyle(
                        color: kTextPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: TextStyle(color: kTextSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadPrescriptions,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            )
          : prescriptions.isEmpty
    ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medication_outlined,
                size: 80, color: kTextSecondary),
            const SizedBox(height: 15),
            Text(
              'No prescriptions yet!',
              style: TextStyle(
                  color: kTextPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      )
    : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: prescriptions.length,
        itemBuilder: (context, index) {
          final item = prescriptions[index];
          final medicineName = _firstNonEmpty(
            item,
            ['medicine_name', 'name', 'medication_name'],
            fallback: 'Medicine #${_firstNonEmpty(item, ['medicine_id'], fallback: '${index + 1}')}',
          );
          final scheduleTime = _firstNonEmpty(
            item,
            ['schedule_time', 'time'],
            fallback: 'Unknown time',
          );
          final level = _firstNonEmpty(
            item,
            ['alzhiemer_level', 'alzheimer_level'],
            fallback: 'Not specified',
          );
          final notes = _firstNonEmpty(
            item,
            ['notes', 'instruction'],
            fallback: '',
          );

          return Card(
            color: kSecondary,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            margin: const EdgeInsets.only(bottom: 15),
            child: ListTile(
              title: Text(
                medicineName,
                style: TextStyle(color: kTextPrimary, fontSize: 18),
              ),
              subtitle: Text(
                notes.isEmpty
                    ? '$scheduleTime - Level: $level'
                    : '$scheduleTime - Level: $level\n$notes',
                style: TextStyle(color: kTextSecondary),
              ),
              leading: const Icon(Icons.medication, color: kTextSecondary),
            ),
          );
        },
      ),
    );
  }
}
