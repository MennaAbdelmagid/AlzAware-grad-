import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  static const String baseUrl = 'http://56.228.63.146:5005';

  // 1. تسجيل الدخول والحصول على الـ Token (النسخة المحسنة)
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      debugPrint('Attempting login for: $username');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      debugPrint('API Response Status: ${response.statusCode}');
      debugPrint('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        // Success - parse the response and prefer the doctor object
        try {
          final decoded = jsonDecode(response.body);
          Map<String, dynamic>? doctor;
          Map<String, dynamic>? dataBlock;
          String? token;

          if (decoded is Map<String, dynamic>) {
            final data = decoded['data'];
            if (data is Map<String, dynamic>) {
              dataBlock = data;
              doctor = data['doctor'] as Map<String, dynamic>? ?? data['user'] as Map<String, dynamic>?;
              token = data['token'] as String?;
            }
            // Fallback: check root of decoded response
            doctor ??= decoded['doctor'] as Map<String, dynamic>? ?? decoded['user'] as Map<String, dynamic>?;
            token ??= decoded['token'] as String?;
          }

          final mergedDoctorData = <String, dynamic>{
            if (dataBlock != null) ...dataBlock,
            if (doctor != null) ...doctor,
            if (token != null) 'token': token,
          };

          return {
            'success': true,
            'data': mergedDoctorData.isNotEmpty ? mergedDoctorData : decoded,
          };
        } on FormatException catch (e) {
          debugPrint('Login JSON parse error (success case): $e');
          return {
            'success': false,
            'error': 'Unexpected response format from server.',
          };
        }
      } else {
        // Error - return error message, but don't assume JSON
        String message = 'Login failed. Please check your credentials.';
        if (response.body.isNotEmpty) {
          try {
            final decodedError = jsonDecode(response.body);
            if (decodedError is Map && decodedError['message'] != null) {
              message = decodedError['message'].toString();
            }
          } on FormatException {
            // Body is not JSON (e.g. HTML) – keep default message
            debugPrint('Non-JSON error response: ${response.body.substring(0, 50)}');
          }
        }

        return {
          'success': false,
          'error': message,
        };
      }
    } catch (e) {
      debugPrint('Login Error: $e');
      // Network or other errors
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }

  // 2. جلب قائمة المرضى الخاصين بالطبيب
  Future<List<dynamic>> getMyPatients(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/my-patients'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint('=== GET MY PATIENTS ===');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        debugPrint('Decoded type: ${decoded.runtimeType}');

        // لو الـ response نفسه List
        if (decoded is List) {
          debugPrint('Response is direct List with ${decoded.length} items');
          return decoded;
        }

        if (decoded is Map<String, dynamic>) {
          final data = decoded['data'];
          debugPrint('decoded["data"] type: ${data.runtimeType}');

          // لو data هي List مباشرة
          if (data is List) {
            debugPrint('data is List with ${data.length} items');
            return data;
          }

          // لو data هي Map، ندور على أي List جواها
          if (data is Map<String, dynamic>) {
            debugPrint('data is Map with keys: ${data.keys.toList()}');
            
            // نجرب الـ keys المحتملة بالترتيب
            for (final key in ['patients', 'users', 'results', 'items', 'records']) {
              if (data[key] is List) {
                debugPrint('Found List in data["$key"] with ${(data[key] as List).length} items');
                return data[key] as List<dynamic>;
              }
            }

            // لو مفيش list معروفة، ندور على أول List نلاقيها
            for (final entry in data.entries) {
              if (entry.value is List) {
                debugPrint('Found List in data["${entry.key}"] with ${(entry.value as List).length} items');
                return entry.value as List<dynamic>;
              }
            }

            // لو الـ data نفسها تشبه بيانات مريض واحد (فيها name أو id)
            if (data.containsKey('name') || data.containsKey('id') || data.containsKey('_id')) {
              debugPrint('data looks like a single patient object');
              return [data];
            }
          }

          // لو فيه key تانية غير data فيها List
          for (final entry in decoded.entries) {
            if (entry.key != 'success' && entry.key != 'message' && entry.value is List) {
              debugPrint('Found List in decoded["${entry.key}"] with ${(entry.value as List).length} items');
              return entry.value as List<dynamic>;
            }
          }
        }

        debugPrint('Could not extract patients list from response');
        return [];
      } else {
        debugPrint('API error: ${response.statusCode} - ${response.body}');
        throw Exception('فشل في تحميل قائمة المرضى: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('getMyPatients Error: $e');
      rethrow;
    }
  }

  // 3. إضافة دواء جديد لمريض (Prescription)
  Future<Map<String, dynamic>> addPrescription({
    required String token,
    required String patientId,
    required int medicineId,
    required String scheduleTime,
    String alzhiemerLevel = "Mild_to_Moderate",
    String notes = "",
  }) async {
    try {
      final body = {
        "patient_id": patientId,
        "medicine_id": medicineId,
        "schedule_time": scheduleTime,
        "alzhiemer_level": alzhiemerLevel,
        "notes": notes,
      };

      debugPrint('=== ADD PRESCRIPTION ===');
      debugPrint('URL: $baseUrl/user/prescriptions');
      debugPrint('patient_id: $patientId');
      debugPrint('Body: ${jsonEncode(body)}');

      final response = await http.post(
        Uri.parse('$baseUrl/user/prescriptions'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      final success = response.statusCode == 200 || response.statusCode == 201;
      return {
        'success': success,
        'statusCode': response.statusCode,
        'message': success ? 'Saved successfully' : response.body,
      };
    } catch (e) {
      debugPrint('Add Prescription Error: $e');
      return {
        'success': false,
        'statusCode': 0,
        'message': 'Network error: $e',
      };
    }
  }

  // 4. جلب أدوية المريض - بنجرب أكتر من endpoint
  Future<List<dynamic>> getPatientPrescriptions(String token, {String? patientId}) async {
    // نجرب الـ endpoints المحتملة بالترتيب
    final endpoints = <String>[
      if (patientId != null && patientId.isNotEmpty)
        '$baseUrl/user/prescriptions/$patientId',
      if (patientId != null && patientId.isNotEmpty)
        '$baseUrl/user/prescriptions?patient_id=$patientId',
      '$baseUrl/user/my-prescriptions',
      '$baseUrl/user/prescriptions',
    ];

    for (final url in endpoints) {
      try {
        debugPrint('=== GET PRESCRIPTIONS: $url ===');
        final response = await http.get(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        debugPrint('Status: ${response.statusCode}');
        debugPrint('Body: ${response.body}');

        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          List<dynamic> result = [];

          if (decoded is List) {
            result = decoded;
          } else if (decoded is Map<String, dynamic>) {
            final data = decoded['data'];
            if (data is List) {
              result = data;
            } else if (data is Map<String, dynamic>) {
              // ندور على أول List جوا الـ data
              for (final entry in data.entries) {
                if (entry.value is List) {
                  result = entry.value as List<dynamic>;
                  break;
                }
              }
            }
            // لو مفيش data، ندور في الـ decoded نفسه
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
            debugPrint('Found ${result.length} prescriptions from $url');
            return result;
          }
        }
      } catch (e) {
        debugPrint('Error fetching from $url: $e');
      }
    }

    debugPrint('No prescriptions found from any endpoint');
    return [];
  }

  // 5. تحديث رمز الجهاز للإشعارات (FCM Token)
  Future<void> updateDeviceToken(String token, String fcmToken) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/user/device-token'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({"fcm_token": fcmToken}),
      );
    } catch (e) {
      debugPrint('Update Device Token Error: $e');
    }
  }
}
