import 'package:flutter/material.dart';
import '../widgets/doctor_menu_drawer.dart';
import '../widgets/shared_widgets.dart';
import '../app_theme.dart';
import 'patients_page.dart';
import '../mri_upload_screen.dart';

import 'package:grad3/services/api_service.dart';

class DoctorDashboardPage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const DoctorDashboardPage({super.key, required this.userData});

  @override
  State<DoctorDashboardPage> createState() => _DoctorDashboardPageState();
}

class _DoctorDashboardPageState extends State<DoctorDashboardPage> {
  List<dynamic> _doctorPatients = [];
  bool _isLoadingCount = false;

  @override
  void initState() {
    super.initState();
    _doctorPatients = (widget.userData['patients'] as List<dynamic>?) ?? [];
    
    // If login didn't return patients, fetch them dynamically
    if (_doctorPatients.isEmpty) {
      _fetchPatientsCount();
    }
  }

  Future<void> _fetchPatientsCount() async {
    final token = (widget.userData['token'] as String?) ?? '';
    if (token.isEmpty) return;

    setState(() {
      _isLoadingCount = true;
    });

    try {
      final fetchedPatients = await ApiService().getMyPatients(token);
      if (mounted) {
        setState(() {
          _doctorPatients = fetchedPatients;
          widget.userData['patients'] = fetchedPatients;
          widget.userData['patientsCount'] = fetchedPatients.length;
          _isLoadingCount = false;
        });
      }
    } catch (e) {
      debugPrint('Failed to fetch patients for dashboard: $e');
      if (mounted) {
        setState(() {
          _isLoadingCount = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String doctorName =
        (widget.userData['name'] as String?) ?? 
        (widget.userData['fullName'] as String?) ?? 
        (widget.userData['doctor_name'] as String?) ?? 
        (widget.userData['username'] as String?) ?? 
        (widget.userData['first_name'] as String?) ?? 
        'Doctor';

    final int patientsCount =
        (widget.userData['patientsCount'] as int?) ?? _doctorPatients.length;
    
    final String userToken = (widget.userData['token'] as String?) ?? '';

    return Scaffold(
      drawer: DoctorMenuDrawer(
        current: DoctorMenuSection.dashboard,
        doctorData: widget.userData,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Builder(
                      builder: (innerContext) {
                        return IconButton(
                          onPressed: () {
                            Scaffold.of(innerContext).openDrawer();
                          },
                          icon: const Icon(Icons.menu, color: Colors.white),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome back,',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            doctorName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Here is your summary for today.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // stats cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Patients',
                            value: _isLoadingCount ? '...' : patientsCount.toString(),
                            icon: Icons.people,
                            color: AppColors.primary,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PatientsPage(
                                    token: userToken,
                                    initialPatients: _doctorPatients,
                                    doctorData: widget.userData,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'MRI Scan',
                            value: 'Upload',
                            icon: Icons.document_scanner_outlined,
                            color: Colors.purple,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MriUploadScreen(),
                                ),
                              );
                            },
                          ),
                        ),

                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}