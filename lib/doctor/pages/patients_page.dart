import 'package:flutter/material.dart';
import '../widgets/doctor_menu_drawer.dart';
import 'patient_profile_page.dart';
import 'package:grad3/services/api_service.dart';
import 'package:grad3/services/doctor_service.dart';
import '../services/patient_helper.dart';
import '../app_theme.dart';

class PatientsPage extends StatefulWidget {
  final String token; // لازم نبعت الـ token من صفحة الـ Login لهنا
  final List<dynamic> initialPatients;
  final Map<String, dynamic>? doctorData;

  const PatientsPage({
    super.key,
    required this.token,
    this.initialPatients = const [],
    this.doctorData,
  });

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';
  
  List<dynamic> _allPatients = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  // دالة لجلب المرضى من الـ API
  Future<void> _fetchPatients() async {
    debugPrint('=== FETCH PATIENTS ===');
    debugPrint('Token: ${widget.token.isEmpty ? "EMPTY" : "${widget.token.substring(0, 20)}..."}');
    debugPrint('initialPatients count: ${widget.initialPatients.length}');
    if (widget.initialPatients.isNotEmpty) {
      debugPrint('initialPatients[0] keys: ${widget.initialPatients[0] is Map ? (widget.initialPatients[0] as Map).keys.toList() : "NOT A MAP"}');
    }

    if (widget.token.isEmpty) {
      setState(() {
        _allPatients = List<dynamic>.from(widget.initialPatients);
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final patients = await ApiService().getMyPatients(widget.token);
      debugPrint('API returned ${patients.length} patients');
      if (patients.isNotEmpty) {
        debugPrint('First patient type: ${patients[0].runtimeType}');
        debugPrint('First patient: ${patients[0]}');
        if (patients[0] is Map) {
          debugPrint('First patient keys: ${(patients[0] as Map).keys.toList()}');
        }
      }
      setState(() {
        _allPatients = patients.isNotEmpty
            ? patients
            : List<dynamic>.from(widget.initialPatients);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('FETCH PATIENTS ERROR: $e');
      setState(() {
        _allPatients = List<dynamic>.from(widget.initialPatients);
        _errorMessage = widget.initialPatients.isEmpty ? e.toString() : null;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const background = Colors.white;

    // فلترة المرضى حسب البحث
    final filtered = _allPatients.where((p) {
      if (_searchText.isEmpty) return true;
      final ph = PatientHelper(p is Map<String, dynamic> ? p : {});
      return ph.name.toLowerCase().contains(_searchText.toLowerCase());
    }).toList();

    return Scaffold(
      drawer: DoctorMenuDrawer(
        current: DoctorMenuSection.patients,
        doctorData: widget.doctorData,
      ),
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'My Patients',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchPatients, // زر لتحديث القائمة يدوياً
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search patients by name',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_list_rounded),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 0,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // حالة التحميل أو الخطأ أو عرض البيانات
            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_errorMessage != null)
              Expanded(child: Center(child: Text('Error: $_errorMessage')))
            else if (filtered.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                        ),
                        child: const Icon(
                          Icons.people_outline,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No patients found',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: GridView.builder(
                  itemCount: filtered.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemBuilder: (context, index) {
                    final rawPatient = filtered[index];
                    final ph = PatientHelper(rawPatient is Map<String, dynamic> ? rawPatient : {});
                    final patient = ph.normalized;
                    final List<dynamic> conditions = ph.conditions;
                    final String mainCondition = conditions.isNotEmpty ? conditions.first.toString() : 'Alzheimer\'s';

                    IconData conditionIcon = Icons.medical_services_outlined;
                    Color conditionColor = const Color(0xFF2F80ED);
                    final lower = mainCondition.toLowerCase();
                    
                    if (lower.contains('alzheimer')) {
                      conditionIcon = Icons.psychology_outlined; // أيقونة المخ للزهايمر
                      conditionColor = const Color(0xFF9B51E0);
                    } else if (lower.contains('diabetes') || lower.contains('سكر')) {
                      conditionIcon = Icons.bloodtype_outlined;
                      conditionColor = const Color(0xFFF2994A);
                    } else if (lower.contains('heart') || lower.contains('coronary') || lower.contains('قلب')) {
                      conditionIcon = Icons.favorite_rounded; // القلب فقط لأمراض القلب
                      conditionColor = const Color(0xFFE63946);
                    } else if (lower.contains('pressure') || lower.contains('hypertension') || lower.contains('ضغط')) {
                      conditionIcon = Icons.speed_outlined;
                      conditionColor = const Color(0xFFD97706);
                    } else if (lower.contains('cholesterol')) {
                      conditionIcon = Icons.opacity_outlined;
                      conditionColor = const Color(0xFF059669);
                    } else if (mainCondition != '-' && mainCondition != 'No Disease' && mainCondition != 'None') {
                      conditionIcon = Icons.coronavirus_outlined; // أمراض مزمنة أخرى
                      conditionColor = AppColors.primaryDark;
                    } else {
                      conditionIcon = Icons.health_and_safety_outlined;
                      conditionColor = const Color(0xFF10B981); // سليم
                    }

                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PatientProfilePage(
                              patient: patient,
                              token: widget.token, // نمرر الـ token لصفحة البروفايل
                            ),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                    CircleAvatar(
                                      radius: 26,
                                      backgroundColor: AppColors.primaryLight.withOpacity(0.1),
                                      child: const Icon(Icons.person, color: AppColors.primary, size: 28),
                                    ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ph.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Age ${ph.age} • ${ph.city}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: conditionColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 4,
                                    runSpacing: 2,
                                    children: [
                                      Icon(conditionIcon, size: 14, color: conditionColor),
                                      Text(
                                        mainCondition,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: conditionColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}