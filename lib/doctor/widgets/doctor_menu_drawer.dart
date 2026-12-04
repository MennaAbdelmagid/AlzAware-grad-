import 'package:flutter/material.dart';
import '../pages/doctor_dashboard_page.dart';
import '../pages/patients_page.dart';
import '../pages/doctor_profile_page.dart';
import '../../sign_in.dart';
import '../mri_upload_screen.dart';
import '../app_theme.dart';

enum DoctorMenuSection {
  dashboard,
  patients,
  settings,
  profile,
  mriUpload,
}

class DoctorMenuDrawer extends StatelessWidget {
  final DoctorMenuSection current;
  final Map<String, dynamic>? doctorData;

  const DoctorMenuDrawer({
    super.key,
    required this.current,
    this.doctorData,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final String name =
        (doctorData?['name'] as String?) ?? 
        (doctorData?['fullName'] as String?) ?? 
        (doctorData?['doctor_name'] as String?) ?? 
        (doctorData?['username'] as String?) ?? 
        (doctorData?['first_name'] as String?) ?? 
        'Dr. Sarah Ahmed';
    final String specialization =
        (doctorData?['specialization'] as String?) ?? 'Neurology Specialist';
        
    // 👇 ضفنا السطر ده عشان نسحب التوكن من بيانات الدكتور
    final String userToken = (doctorData?['token'] as String?) ?? '';

    return Drawer(
      width: width * 0.65, 
      backgroundColor: Colors.transparent,
      child: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.background, 
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(22.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            specialization,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),
              const SizedBox(height: 10),

              _DrawerItem(
                icon: Icons.dashboard_outlined,
                label: 'Dashboard',
                isSelected: current == DoctorMenuSection.dashboard,
                onTap: () {
                  Navigator.pop(context); 

                  if (current != DoctorMenuSection.dashboard) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DoctorDashboardPage(
                          userData: doctorData ?? const {},
                        ),
                      ),
                      (route) => false, 
                    );
                  }
                },
              ),
              _DrawerItem(
                icon: Icons.people_outline,
                label: 'Patients',
                isSelected: current == DoctorMenuSection.patients,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      // 👇 شيلنا const وبعتنا الـ token + المرضى المبدئيين
                      builder: (_) => PatientsPage(
                        token: userToken,
                        initialPatients:
                            (doctorData?['patients'] as List<dynamic>?) ??
                                const [],
                        doctorData: doctorData,
                      ),
                    ),
                  );
                },
              ),
              _DrawerItem(
                icon: Icons.document_scanner_outlined,
                label: 'MRI Scan',
                isSelected: current == DoctorMenuSection.mriUpload,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MriUploadScreen(),
                    ),
                  );
                },
              ),



              _DrawerItem(
                icon: Icons.person_outline,
                label: 'Profile',
                isSelected: current == DoctorMenuSection.profile,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DoctorProfilePage(
                        doctorData: doctorData,
                      ),
                    ),
                  );
                },
              ),


              const Spacer(),

              Padding(
                padding: const EdgeInsets.all(20.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SignInScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.logout,
                          color: Colors.red,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: isSelected
          ? BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryDark.withOpacity(0.15),
                  AppColors.primaryDark.withOpacity(0.05),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              border: const Border(
                left: BorderSide(color: AppColors.primaryDark, width: 4),
              ),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primaryDark.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : null,
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: isSelected
                      ? AppColors.primaryDark
                      : Colors.blueGrey.shade400,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.blueAccent : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}