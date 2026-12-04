import 'package:flutter/material.dart';
import 'package:grad3/services/api_service.dart';
import '../services/patient_helper.dart';
import '../app_theme.dart';

class PatientProfilePage extends StatefulWidget {
  final Map<String, dynamic> patient;
  final String token; // استقبال الـ token من الصفحة السابقة

  const PatientProfilePage({super.key, required this.patient, required this.token});

  @override
  State<PatientProfilePage> createState() => _PatientProfilePageState();
}

class _PatientProfilePageState extends State<PatientProfilePage> {
  static const Color _background = Colors.white;

  late List<Map<String, dynamic>> _medications;
  late PatientHelper _ph;
  bool _isSaving = false;
  bool _isLoadingMeds = true;

  // Map لربط اسم الدواء بالـ ID بتاعه في الـ Database
  final Map<String, int> drugIds = {
    'Donepezil': 1,
    'Memantine': 2,
    'Rivastigmine': 3,
    'Galantamine': 4,
    'Aspirin': 5,
    'Metformin': 6,
    'Amlodipine': 7,
    'Other': 8,
  };

  @override
  void initState() {
    super.initState();
    _ph = PatientHelper(widget.patient);
    _medications = [];
    
    // جلب الأدوية من السيرفر
    _loadPrescriptionsFromServer();
  }

  Future<void> _loadPrescriptionsFromServer() async {
    if (widget.token.isEmpty) {
      setState(() => _isLoadingMeds = false);
      return;
    }
    
    setState(() => _isLoadingMeds = true);
    try {
      final prescriptions = await ApiService().getPatientPrescriptions(
        widget.token,
        patientId: _ph.id,
      );
      
      if (mounted) {
        setState(() {
          if (prescriptions.isNotEmpty) {
            _medications = prescriptions.map<Map<String, dynamic>>((p) {
              final map = Map<String, dynamic>.from(p as Map);
              if (!map.containsKey('name') && map.containsKey('medicine_id')) {
                final medId = map['medicine_id'];
                final entry = drugIds.entries.where((e) => e.value == medId).firstOrNull;
                map['name'] = entry?.key ?? 'Medicine ID: $medId';
              }
              if (!map.containsKey('schedule') && map.containsKey('schedule_time')) {
                map['schedule'] = map['schedule_time'];
              }
              
              String notesStr = map['notes']?.toString() ?? map['sideEffects']?.toString() ?? '';
              
              // محاولة استخراج الجرعة وعدد المرات من الملاحظات
              String extractedDose = 'Not specified';
              String extractedTimes = '1';
              
              final doseMatch = RegExp(r'Dose:\s*([^,]+)').firstMatch(notesStr);
              if (doseMatch != null) {
                extractedDose = doseMatch.group(1)?.trim() ?? 'Not specified';
              }
              
              final timesMatch = RegExp(r'Times/Day:\s*([^)]+)').firstMatch(notesStr);
              if (timesMatch != null) {
                extractedTimes = timesMatch.group(1)?.trim() ?? '1';
              }
              
              // تنظيف الملاحظات من النص المضاف
              notesStr = notesStr.replaceAll(RegExp(r'\s*\(Dose:[^)]+\)'), '').trim();
              map['sideEffects'] = notesStr;

              if (!map.containsKey('dose') || map['dose'] == null) {
                map['dose'] = extractedDose;
              }
              if (!map.containsKey('timesPerDay') || map['timesPerDay'] == null) {
                map['timesPerDay'] = extractedTimes;
              }
              
              return map;
            }).toList();
          } else {
            // لو السيرفر مرجعش حاجة، نستخدم الأدوية اللي جاية مع بيانات المريض
            final raw = _ph.medications;
            _medications = raw.map<Map<String, dynamic>>((m) {
              return Map<String, dynamic>.from(m as Map);
            }).toList();
          }
          _isLoadingMeds = false;
        });
      }
    } catch (e) {
      debugPrint('Load prescriptions error: $e');
      if (mounted) setState(() => _isLoadingMeds = false);
    }
  }

  Future<void> _openMedicationSheet({int? index}) async {
    final isEdit = index != null;
    Map<String, dynamic>? existing;
    if (isEdit) {
      existing = _medications[index!];
    }

    final TextEditingController doseController = TextEditingController(
      text: isEdit ? (existing?['dose']?.toString() ?? '') : '',
    );
    final TextEditingController timesPerDayController = TextEditingController(
      text: isEdit ? (existing?['timesPerDay']?.toString() ?? '') : '',
    );
    final TextEditingController sideEffectsController = TextEditingController(
      text: isEdit ? (existing?['sideEffects']?.toString() ?? '') : '',
    );

    final List<String> drugOptions = drugIds.keys.toList();

    String selectedDrugName = isEdit
        ? (existing?['name']?.toString() ?? drugOptions.first)
        : drugOptions.first;

    if (!drugOptions.contains(selectedDrugName)) {
      drugOptions.add(selectedDrugName);
      drugIds[selectedDrugName] = 8; // ID افتراضي للأدوية الغير معروفة
    }

    // قيم مستوى الألزهايمر المقبولة من السيرفر
    const alzheimerOptions = ['Mild_to_Moderate', 'Moderate_to_Severe', 'No_Disease'];
    String selectedAlzheimerLevel = isEdit
        ? (existing?['alzhiemerLevel']?.toString() ?? 'Mild_to_Moderate')
        : 'Mild_to_Moderate';
    if (!alzheimerOptions.contains(selectedAlzheimerLevel)) {
      selectedAlzheimerLevel = 'Mild_to_Moderate';
    }

    DateTime? selectedDate;
    TimeOfDay? selectedTime;
    String? existingSchedule = (isEdit && existing != null) ? existing!['schedule']?.toString() : null;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            
            // دوال اختيار الوقت والتاريخ
            Future<void> pickDate() async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: now,
                firstDate: now.subtract(const Duration(days: 1)),
                lastDate: now.add(const Duration(days: 365)),
              );
              if (picked != null) setModalState(() => selectedDate = picked);
            }

            Future<void> pickTime() async {
              final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
              if (picked != null) setModalState(() => selectedTime = picked);
            }

            String scheduleLabel() {
              if (selectedDate != null && selectedTime != null) {
                final d = selectedDate!;
                final t = selectedTime!;
                final formattedTime = '${t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod}:${t.minute.toString().padLeft(2, '0')} ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
                return '${d.day}/${d.month}/${d.year} • $formattedTime';
              }
              if (existingSchedule != null && existingSchedule!.isNotEmpty) return existingSchedule!;
              return 'Select date & time';
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 16, right: 16, top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40, height: 4, margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(999)),
                      ),
                    ),
                    Text(
                      isEdit ? 'Edit Medication' : 'Add Medication',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: selectedDrugName,
                      items: drugOptions.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedDrugName = val);
                      },
                      decoration: InputDecoration(
                        labelText: 'Medication name', filled: true, fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: doseController,
                      decoration: InputDecoration(labelText: 'Dose (e.g. 500 mg)', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: timesPerDayController, keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Times per day', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      value: selectedAlzheimerLevel,
                      items: alzheimerOptions.map((level) {
                        // عرض الاسم بشكل أحسن للمستخدم
                        final display = level.replaceAll('_', ' ');
                        return DropdownMenuItem(value: level, child: Text(display));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedAlzheimerLevel = val);
                      },
                      decoration: InputDecoration(
                        labelText: 'Alzheimer Level',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),

                    const Text('Schedule (like an alarm)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: OutlinedButton.icon(onPressed: pickDate, icon: const Icon(Icons.calendar_today, size: 18), label: const Text('Select date'))),
                        const SizedBox(width: 8),
                        Expanded(child: OutlinedButton.icon(onPressed: pickTime, icon: const Icon(Icons.access_time, size: 18), label: const Text('Select time'))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(scheduleLabel(), style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                    const SizedBox(height: 12),

                    TextField(
                      controller: sideEffectsController, maxLines: 3,
                      decoration: InputDecoration(labelText: 'Expected side effects', alignLabelWithHint: true, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                    ),
                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : () async {
                          if (doseController.text.trim().isEmpty || timesPerDayController.text.trim().isEmpty || selectedDrugName.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
                            return;
                          }

                          setModalState(() => _isSaving = true);

                          // تجهيز الوقت للـ API (بصيغة HH:mm)
                          String apiScheduleTime = "08:30"; // وقت افتراضي
                          if (selectedTime != null) {
                            apiScheduleTime = '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}';
                          }

                          // استخراج الـ ID من بيانات المريض - بنجرب كل الـ keys المحتملة
                          final patientId = (widget.patient['id'] ?? widget.patient['_id'] ?? widget.patient['user_id'] ?? widget.patient['patient_id'] ?? '')?.toString() ?? '';
                          
                          debugPrint('=== PATIENT DATA ===');
                          debugPrint('Patient keys: ${widget.patient.keys.toList()}');
                          debugPrint('Patient ID used: $patientId');
                          debugPrint('Full patient: ${widget.patient}');

                          final doseVal = doseController.text.trim();
                          final timesVal = timesPerDayController.text.trim();
                          final notesVal = sideEffectsController.text.trim();
                          
                          // نرسلها كـ fields وأيضاً نضعها في الملاحظات كاحتياطي لو السيرفر مبيحفظهاش
                          final String combinedNotes = "$notesVal (Dose: $doseVal, Times/Day: $timesVal)".trim();

                          // استدعاء الـ API
                          final result = await ApiService().addPrescription(
                            token: widget.token,
                            patientId: patientId,
                            medicineId: drugIds[selectedDrugName] ?? 8,
                            scheduleTime: apiScheduleTime,
                            alzhiemerLevel: selectedAlzheimerLevel,
                            notes: combinedNotes,
                          );

                          setModalState(() => _isSaving = false);

                          if (result['success'] == true) {
                            // نجح الحفظ في الباك إند، نحدث الواجهة
                            String finalSchedule = scheduleLabel();
                            final newMed = {
                              'name': selectedDrugName,
                              'dose': doseController.text.trim(),
                              'timesPerDay': int.tryParse(timesPerDayController.text.trim()) ?? timesPerDayController.text.trim(),
                              'schedule': finalSchedule,
                              'sideEffects': sideEffectsController.text.trim(),
                            };

                            setState(() {
                              if (isEdit && index != null) {
                                _medications[index] = newMed;
                              } else {
                                _medications.add(newMed);
                              }
                            });

                            if(mounted) Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medication saved successfully')));
                          } else {
                            final msg = result['message']?.toString() ?? 'Unknown error';
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $msg'), duration: const Duration(seconds: 5)));
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          backgroundColor: AppColors.primary, foregroundColor: Colors.white,
                        ),
                        child: _isSaving 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                            : Text(isEdit ? 'Save changes' : 'Add medication'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> conditions = _ph.conditions;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
        title: Text(
          _ph.name,
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16, offset: const Offset(0, 8))],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40, backgroundColor: AppColors.primaryLight.withOpacity(0.1),
                    child: const Icon(Icons.person, color: AppColors.primary, size: 40),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _ph.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text('Age: ${_ph.age} • ${_ph.gender}', style: const TextStyle(fontSize: 13, color: Colors.black54)),
                        const SizedBox(height: 4),
                        Text('City: ${_ph.city}', style: const TextStyle(fontSize: 13, color: Colors.black54)),
                        const SizedBox(height: 4),
                        Text('Phone: ${_ph.phone}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        if (_ph.email != '-') ...[
                          const SizedBox(height: 4),
                          Text('Email: ${_ph.email}', style: const TextStyle(fontSize: 13, color: Colors.black54)),
                        ],
                        if (_ph.alzheimerLevel != '-') ...[
                          const SizedBox(height: 4),
                          Text('Level: ${_ph.alzheimerLevel.replaceAll('_', ' ')}', style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w500)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (conditions.isNotEmpty) ...[
              const Text('Medical Conditions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16, offset: const Offset(0, 8))],
                ),
                child: Wrap(
                  spacing: 8, runSpacing: 8,
                  children: conditions.map((c) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.primaryLight.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                    child: Text(c.toString(), style: const TextStyle(fontSize: 12, color: Colors.black87)),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            const Text('Medications & Schedule', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
            const SizedBox(height: 8),
            if (_isLoadingMeds)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else
            if (_medications.isNotEmpty)
              Column(
                children: List.generate(_medications.length, (index) {
                  final m = _medications[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16, offset: const Offset(0, 8))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(m['name'].toString(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primary))),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _openMedicationSheet(index: index);
                                } else if (value == 'delete') {
                                  setState(() => _medications.removeAt(index));
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(value: 'delete', child: Text('Delete')),
                              ],
                              icon: const Icon(Icons.more_vert, size: 20, color: Colors.black54),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('Dose: ${m['dose']}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        Text('Times per day: ${m['timesPerDay']}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        if (m['schedule'] != null && m['schedule'].toString().isNotEmpty)
                          Text('Schedule: ${m['schedule']}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        if (m['sideEffects'] != null && m['sideEffects'].toString().isNotEmpty && m['sideEffects'].toString().toLowerCase() != 'none') ...[
                          const SizedBox(height: 6),
                          Text('Notes: ${m['sideEffects']}', style: const TextStyle(fontSize: 13, color: Colors.black54, fontStyle: FontStyle.italic)),
                        ],
                      ],
                    ),
                  );
                }),
              )
            else
              Container(
                width: double.infinity, padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 3))]),
                child: const Text('No medications added yet.', style: TextStyle(fontSize: 13, color: Colors.black54)),
              ),

            const SizedBox(height: 16),

            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _openMedicationSheet(),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: AppColors.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'Add / Edit Medication & Schedule',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}