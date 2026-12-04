import 'dart:convert';
import 'package:grad3/models/patient_model.dart';
import 'package:grad3/models/user_session.dart';
import 'package:http/http.dart' as http;

class PatientService {
  static const String _baseUrl = 'http://56.228.63.146:5005';

  /// Handles `{ patient: {...} }`, `{ data: { patient: {...} } }`, or a flat patient map.
  static Map<String, dynamic> parsePatientFromProfileResponse(
      Map<String, dynamic> decoded) {
    if (decoded['patient'] is Map) {
      return Map<String, dynamic>.from(
        decoded['patient']! as Map<dynamic, dynamic>,
      );
    }
    if (decoded['data'] is Map) {
      final data = Map<String, dynamic>.from(
        decoded['data']! as Map<dynamic, dynamic>,
      );
      if (data['patient'] is Map) {
        return Map<String, dynamic>.from(
          data['patient']! as Map<dynamic, dynamic>,
        );
      }
      if (data['name'] != null || data['email'] != null) {
        return data;
      }
    }
    if (decoded['name'] != null || decoded['email'] != null) {
      return Map<String, dynamic>.from(decoded);
    }
    throw Exception('Profile response has no patient object');
  }

  // -------------------- REGISTER PATIENT --------------------
static Future<bool> registerPatient(Patient patient, String password) async {
  final url =
      Uri.parse('http://56.228.63.146:5005/auth/register/patient');

  try {
    final body = {
  "name": patient.name,
  "email": patient.email,
  "password": password,
  "age": patient.age.toString(),
  "gender": patient.gender.toLowerCase(),
  "phone": patient.phone,
  "city": patient.city,
  "address": patient.address,
  "hospital_address": patient.hospitalAddress,
  "doctor_id": patient.doctorId,
  "care_giver_id": patient.caregiverId,
  "chronic_disease": patient.chronicDiseases,
};


    print("=== REGISTER REQUEST ===");
    print("URL: $url");
    print("BODY: ${jsonEncode(body)}");


    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    print("=== REGISTER RESPONSE ===");
    print("STATUS Code: ${response.statusCode}");
    print("Response BODY: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      throw Exception(
          "Registration failed: ${response.statusCode} - ${response.body}");
    }
  } catch (e) {
    print("REGISTER ERROR: $e");
    rethrow; // 🔥 important so UI knows it failed
  }
}


  // -------------------- FETCH PATIENT --------------------
   static Future<Patient?> fetchPatient(String token, String patientId) async {
    // Correct endpoint
    final url = Uri.parse('http://56.228.63.146:5005/patient/profile');

    try {
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final patientMap = parsePatientFromProfileResponse(decoded);
        return Patient.fromJson(patientMap);
      } else {
        print("Failed to fetch patient: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      print("Error fetching patient: $e");
      return null;
    }
  }

  // -------------------- FETCH PRESCRIPTIONS --------------------
 static Future<List<Map<String, dynamic>>> fetchPrescriptions() async {
  if (UserSession.token == null || UserSession.token!.isEmpty) {
    throw Exception('No auth token found. Please sign in again.');
  }

  // 1. Updated URL to 'my-prescriptions'
  final url = Uri.parse('$_baseUrl/user/my-prescriptions');

  // 2. Changed from http.post to http.get
  final response = await http.get(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${UserSession.token}',
    },
  );

  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw Exception(
        'Failed to fetch prescriptions: ${response.statusCode} - ${response.body}');
  }

  final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    List<dynamic> rawList = [];

    if (decoded is Map<String, dynamic>) {
      // 1. Get the 'data' map
      final data = decoded['data'];
      
      if (data is Map<String, dynamic>) {
        // 2. Get the 'prescriptions' list from inside 'data'
        if (data['prescriptions'] is List) {
          rawList = data['prescriptions'];
        }
      } else if (data is List) {
        // Fallback in case 'data' is the list itself
        rawList = data;
      }
    } else if (decoded is List) {
      rawList = decoded;
    }

    // Convert to the correct type for your UI
    return rawList
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
 }


// -------------------- GET PROFILE --------------------
    static Future<Patient> getPatientProfile() async {
    final url = Uri.parse('http://56.228.63.146:5005/patient/profile');

    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${UserSession.token}"
      },
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final patientMap = parsePatientFromProfileResponse(decoded);
      return Patient.fromJson(patientMap);
    } else {
      throw Exception(
          "Failed to fetch patient profile: ${response.statusCode} - ${response.body}");
    }
  }


// -------------------- UPDATE PROFILE --------------------
  /// Only fields accepted by `PATCH /user/updateme` (backend forbids `doctor_id` / `care_giver_id`).
  static Map<String, dynamic> _updateMePayload(Patient p) {
    return {
      'name': p.name,
      'email': p.email,
      'age': p.age.toString(),
      'gender': p.gender.toLowerCase(),
      'phone': p.phone,
      'city': p.city,
      'address': p.address,
      'hospital_address': p.hospitalAddress,
      'chronic_disease': p.chronicDiseases,
    };
  }

  /// Returns `null` on success, or a short error message (includes server body on 422).
  static Future<String?> updateProfile(Patient patient) async {
    final url = Uri.parse('$_baseUrl/user/updateme');

    try {
      final response = await http.patch(
        url,
        headers: {
          'Authorization': 'Bearer ${UserSession.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(_updateMePayload(patient)),
      );

      print("--- UPDATE DEBUG ---");
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return null;
      }
      print('Error: ${response.body}');
      return _formatUpdateError(response.statusCode, response.body);
    } catch (e) {
      print('Exception: $e');
      return e.toString();
    }
  }

  static String _formatUpdateError(int status, String body) {
    if (body.isEmpty) {
      return 'Update failed ($status)';
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is List) {
        return decoded.map((e) {
          if (e is Map) {
            final msg = e['msg']?.toString();
            final loc = e['loc'];
            if (msg != null && loc != null) return '$loc: $msg';
            return msg ?? e.toString();
          }
          return e.toString();
        }).join('; ');
      }
      if (decoded is Map && decoded['detail'] != null) {
        final d = decoded['detail'];
        if (d is List) {
          return d.map((e) => e.toString()).join('; ');
        }
        return d.toString();
      }
      if (decoded is Map && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } catch (_) {}
    return 'Update failed ($status): $body';
  }

// -------------------- Deactivate Profile --------------------
 static Future<bool> deleteProfile() async {
  final url = Uri.parse('http://56.228.63.146:5005/user/deleteme');

  print("Attempting deactivate. Token: ${UserSession.token}");

  try {
    // Check if token exists before making the call
    if (UserSession.token == null || UserSession.token!.isEmpty) {
      print('Deactivate error: No auth token found.');
      return false;
    }

    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer ${UserSession.token}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({}), // Some APIs require a body even for DELETE
    ).timeout(const Duration(seconds: 10)); // Added a timeout

    if (response.statusCode == 200) {
      // Logic: Clear local session data after successful deactivation
      // UserSession.clear(); 
      return true;
    } else {
      // Handle specific status codes if needed
      print('Deactivate status: ${response.statusCode}');
      print('Deactivate Response: ${response.body}');
      return response.statusCode == 200 || response.statusCode == 204;
    }
  } catch (e) {
    print('Exception during profile deactivation: $e');
    return false;
  }
}
}
