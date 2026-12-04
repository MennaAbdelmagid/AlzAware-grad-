class CaregiverModel {
  final String name;
  final String email;
  final String? password; // Optional during login response
  final String phone;
  final String city;
  final String address;
  final String relation;
  final String? caregiverId;
  final List<dynamic>? patients; // The list of patients from the server

  CaregiverModel({
    required this.name,
    required this.email,
    this.password,
    required this.phone,
    required this.city,
    required this.address,
    required this.relation,
    this.caregiverId,
    this.patients,
  });

  // Convert JSON from Server to CaregiverModel
  factory CaregiverModel.fromJson(Map<String, dynamic> json) {
    return CaregiverModel(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      relation: json['relation'] ?? '',
      caregiverId: json['care_giver_id'],
      patients: json['patients'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "email": email,
      if (password != null) "password": password,
      "phone": phone,
      "city": city,
      "address": address,
      "relation": relation,
    };
  }
}