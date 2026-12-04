class UserSession {
  static String? token;
  static String? userId;
  static String? name;
  static String? email;
  static String? role;

  /// Filled on doctor sign-in from `data.doctor.patients` (backend login response).
  static List<Map<String, dynamic>> doctorPatients = [];
  /// Filled on caregiver sign-in from `data.caregiver.patients` (backend login response).
  static List<Map<String, dynamic>> caregiverPatients = [];

  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  static void clear() {
    token = null;
    userId = null;
    name = null;
    email = null;
    role = null;
    doctorPatients = [];
    caregiverPatients = [];
  }
}
