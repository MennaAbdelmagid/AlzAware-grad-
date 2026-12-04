class DoctorModel {
  final String name;
  final String email;
  final String password;
  final String specialization;
  final int age;
  final String gender;
  final String phone;
  final String city;
  final String clinicAddress;

  DoctorModel({
    required this.name,
    required this.email,
    required this.password,
    required this.specialization,
    required this.age,
    required this.gender,
    required this.phone,
    required this.city,
    required this.clinicAddress,
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "email": email,
      "password": password,
      "specialization": specialization,
      "age": age,
      "gender": gender,
      "phone": phone,
      "city": city,
      "clinic_address": clinicAddress,
    };
  }
}
