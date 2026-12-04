import 'dart:convert';
import 'dart:io';
import 'package:grad3/models/user_session.dart';
import 'package:http/http.dart' as http;
import '../models/doctor_model.dart';
import 'package:dio/dio.dart' as dio_pkg;

class DoctorService {
  static const String _baseUrl = "http://56.228.63.146:5005";
  static const String _url =
      "$_baseUrl/auth/register/doctor";

  static Future<bool> registerDoctor(DoctorModel doctor) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(doctor.toJson()),
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      return response.statusCode == 200 ||
          response.statusCode == 201;
    } catch (e) {
      print("REGISTER DOCTOR ERROR: $e");
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchMyPatients() async {
    if (UserSession.token == null || UserSession.token!.isEmpty) {
      throw Exception('No doctor token found. Please sign in again.');
    }

    final response = await http.get(
      Uri.parse("$_baseUrl/user/my-patients"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${UserSession.token}",
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
          "Failed to fetch patients: ${response.statusCode} - ${response.body}");
    }

    final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    List<dynamic> items = [];

    if (decoded is List) {
      items = decoded;
    } else if (decoded is Map<String, dynamic>) {
      if (decoded["data"] is List) {
        items = decoded["data"] as List<dynamic>;
      } else if (decoded["data"] is Map) {
        final dataMap = Map<String, dynamic>.from(
          decoded["data"] as Map<dynamic, dynamic>,
        );
        final doctor = dataMap["doctor"] as Map<String, dynamic>?;
        if (doctor != null && doctor["patients"] is List) {
          items = doctor["patients"] as List<dynamic>;
        }
      }
      if (items.isEmpty) {
        if (decoded["patients"] is List) {
          items = decoded["patients"] as List<dynamic>;
        } else if (decoded["myPatients"] is List) {
          items = decoded["myPatients"] as List<dynamic>;
        }
      }
    }

    return items
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> sendPrescription({
    required String patientId,
    required int medicineId,
    required String scheduleTime,
    required String alzhiemerLevel,
    required String notes,
  }) async {
    if (UserSession.token == null || UserSession.token!.isEmpty) {
      throw Exception('No doctor token found. Please sign in again.');
    }

    final response = await http.post(
      Uri.parse("$_baseUrl/user/prescriptions"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${UserSession.token}",
      },
      body: jsonEncode({
        "patient_id": patientId,
        "medicine_id": medicineId,
        "schedule_time": scheduleTime,
        "alzhiemer_level": alzhiemerLevel,
        "notes": notes,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
          "Failed to send prescription: ${response.statusCode} - ${response.body}");
    }
  }

  static Future<List<dynamic>> getHistory(String patientId, String token) async {
    final endpoints = <String>[
      if (patientId.isNotEmpty) '$_baseUrl/user/prescriptions/$patientId',
      if (patientId.isNotEmpty) '$_baseUrl/user/prescriptions?patient_id=$patientId',
      '$_baseUrl/user/my-prescriptions',
      '$_baseUrl/user/prescriptions',
    ];

    for (final url in endpoints) {
      try {
        final response = await http.get(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        if (response.statusCode == 200) {
          final decoded = json.decode(response.body);
          List<dynamic> result = [];

          if (decoded is List) {
            result = decoded;
          } else if (decoded is Map<String, dynamic>) {
            final data = decoded['data'];
            if (data is List) {
              result = data;
            } else if (data is Map<String, dynamic>) {
              for (final entry in data.entries) {
                if (entry.value is List) {
                  result = entry.value as List<dynamic>;
                  break;
                }
              }
            }
            if (result.isEmpty) {
              for (final entry in decoded.entries) {
                if (entry.key != 'success' && entry.key != 'message' && entry.value is List) {
                  result = entry.value as List<dynamic>;
                  break;
                }
              }
            }
          }

          if (result.isNotEmpty) {
            return result;
          }
        }
      } catch (e) {
        print('Error fetching from $url: $e');
      }
    }
    return [];
  }

// -------------------- DEACTIVATE PROFILE --------------------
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

// -------------------- NEW: MRI SCAN UPLOAD --------------------
  static Future<Map<String, dynamic>?> uploadMriScan(File imageFile, {String lang = 'en'}) async {
    // 1. Connection Validation: Secure Token check from your actual UserSession
    if (UserSession.token == null || UserSession.token!.isEmpty) {
      throw Exception('No doctor token found. Please sign in again.');
    }

    final String url = "$_baseUrl/scan/mri";
    final String fileName = imageFile.path.split('/').last;
    
    // Initialize Dio specifically for multipart form uploads
    final dioClient = dio_pkg.Dio();

    // 2. Wrap file payload into MultiPart format
    final dio_pkg.FormData formData = dio_pkg.FormData.fromMap({
      "lang": lang,
      "image": await dio_pkg.MultipartFile.fromFile(
        imageFile.path,
        filename: fileName,
      ),
    });

    try {
      final response = await dioClient.post(
        url,
        data: formData,
        options: dio_pkg.Options(
          headers: {
            "Authorization": "Bearer ${UserSession.token}",
            "Content-Type": "multipart/form-data",
          },
        ),
      );

      print("MRI UPLOAD STATUS: ${response.statusCode}");
      print("MRI UPLOAD RESPONSE: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Dio automatically parses JSON responses into native Dart Maps
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception("Server rejected MRI file: ${response.statusCode}");
      }
    } on dio_pkg.DioException catch (e) {
      print("MRI UPLOAD ERROR: ${e.message}");
      throw Exception("Network error processing your MRI scan request.");
    }
  }

// -------------------- DEVICE TOKEN --------------------
  static Future<void> updateDeviceToken(String token, String fcmToken) async {
    try {
      await http.post(
        Uri.parse('$_baseUrl/user/device-token'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({"fcm_token": fcmToken}),
      );
    } catch (e) {
      print('Update Device Token Error: $e');
    }
  }

}

