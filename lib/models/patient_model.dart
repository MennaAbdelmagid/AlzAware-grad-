class Patient {
  String name;
  String email;
  String password;
  int age;
  String gender;
  String phone;
  String city;
  String address;
  String? doctorId;
  String? caregiverId;
  String hospitalAddress;
  String chronicDiseases;
  String? patientId; // Optional field for patient ID

  Patient({
    required this.name,
    required this.patientId,
    required this.email,
    required this.password,
    required this.age,
    required this.gender,
    required this.phone,
    required this.city,
    required this.address,
    this.doctorId,
    this.caregiverId,
    required this.hospitalAddress,
    required this.chronicDiseases,
  });

 Map<String, dynamic> toJson() {
  return {
    "name": name,
    "email": email,
    "password": password,
    "age": age.toString(),
    "gender": gender.toLowerCase(),
    "phone": phone,
    "city": city,
    "address": address,
    "hospital_address": hospitalAddress,
    "chronic_disease": chronicDiseases,
    "doctor_id": doctorId,
    "care_giver_id": caregiverId,
  };
}

  static int _parseAge(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static String? _strId(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static String? _doctorIdFromJson(Map<String, dynamic> json) {
    final top = _strId(json['doctor_id'] ?? json['doctorId']);
    if (top != null) return top;
    final d = json['doctor'];
    if (d is Map) {
      final m = Map<String, dynamic>.from(d);
      return _strId(m['doctor_id'] ?? m['id']);
    }
    return null;
  }

  static String? _caregiverIdFromJson(Map<String, dynamic> json) {
    final top = _strId(
      json['care_giver_id'] ?? json['caregiver_id'] ?? json['careGiverId'],
    );
    if (top != null) return top;
    final c = json['caregiver'] ?? json['care_giver'];
    if (c is Map) {
      final m = Map<String, dynamic>.from(c);
      return _strId(m['care_giver_id'] ?? m['caregiver_id'] ?? m['id']);
    }
    return null;
  }

factory Patient.fromJson(Map<String, dynamic> json) {
  return Patient(
    name: (json['name'] ?? '').toString(),
    patientId: json['patient_id']?.toString() ?? json['id']?.toString(),
    age: _parseAge(json['age']),
    gender: (json['gender'] ?? '').toString(),
    phone: (json['phone'] ?? '').toString(),
    email: (json['email'] ?? '').toString(),
    password: (json['password'] ?? '').toString(),
    city: (json['city'] ?? '').toString(),
    address: (json['address'] ?? '').toString(),
    hospitalAddress: (json['hospital_address'] ?? '').toString(),
    chronicDiseases: (json['chronic_disease'] ?? json['chronic_diseases'] ?? '')
        .toString(),
    doctorId: _doctorIdFromJson(json),
    caregiverId: _caregiverIdFromJson(json),
  );
}

  /// `PATCH /user/updateme` — omit doctor/caregiver IDs; many backends 422 on those.
  Map<String, dynamic> toUpdateJson() {
    return {
      "name": name,
      "email": email,
      "age": age.toString(),
      "gender": gender.toLowerCase(),
      "phone": phone,
      "city": city,
      "address": address,
      "hospital_address": hospitalAddress,
      "chronic_disease": chronicDiseases,
    };
  }

}
