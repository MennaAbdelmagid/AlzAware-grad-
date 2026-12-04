import 'package:flutter/material.dart';
import '../app_theme.dart';

class DoctorProfilePage extends StatelessWidget {
  final Map<String, dynamic>? doctorData;

  const DoctorProfilePage({super.key, this.doctorData});

  @override
  Widget build(BuildContext context) {
    const background = Colors.white;
    
    // دالة مساعدة للبحث عن القيم بمفاتيح مختلفة (عشان API ممكن يبعتها بأي اسم)
    String getValue(List<String> keys, {String defaultValue = '-'}) {
      if (doctorData == null) return defaultValue;
      for (final key in keys) {
        if (doctorData!.containsKey(key) && doctorData![key] != null && doctorData![key].toString().isNotEmpty) {
          return doctorData![key].toString();
        }
      }
      return defaultValue;
    }

    final data = {
      'name': getValue(['name', 'full_name', 'doctor_name'], defaultValue: 'Doctor Name'),
      'gender': getValue(['gender', 'sex']),
      'specialization': getValue(['specialization', 'speciality', 'title'], defaultValue: 'Specialist'),
      'age': getValue(['age']),
      'email': getValue(['email', 'e_mail']),
      'phone': getValue(['phone', 'mobile', 'phone_number']),
      'city': getValue(['city', 'governorate']),
      'clinicAddress': getValue(['clinicAddress', 'clinic_address', 'address', 'location']),
      'doctorId': getValue(['id', '_id', 'doctorId', 'doctor_id']),
    };

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.person, size: 40, color: Colors.white),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['name'].toString(),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          data['specialization'].toString(),
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),


            const _SectionTitle(title: 'Personal Information'),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _InfoRow(
                      icon: Icons.cake_outlined,
                      label: 'Age',
                      value: data['age'].toString()),
                  const Divider(),
                  _InfoRow(
                      icon: Icons.wc_outlined,
                      label: 'Gender',
                      value: data['gender'].toString()),
                  const Divider(),
                  _InfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: data['email'].toString()),
                  const Divider(),
                  _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: data['phone'].toString()),
                  const Divider(),
                  _InfoRow(
                      icon: Icons.location_city_outlined,
                      label: 'City',
                      value: data['city'].toString()),
                  const Divider(),
                  _InfoRow(
                      icon: Icons.people_outline,
                      label: 'Number of Patients',
                      value: (doctorData?['patientsCount']?.toString() ?? doctorData?['patients']?.length?.toString() ?? '0')),
                ],
              ),
            ),

            const _SectionTitle(title: 'Clinic Information'),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Address',
                    value: data['clinicAddress'].toString(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 12.0, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueGrey.shade400, size: 22),
          const SizedBox(width: 16),
          Text(
            '$label:',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}