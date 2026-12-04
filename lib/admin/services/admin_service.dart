import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:grad3/models/user_session.dart';

class AdminService {
  final String baseUrl = "http://56.228.63.146:5005";
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  String? get adminToken => UserSession.token;

  // 1. Authentication
  Future<bool> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
          "role": "admin",
        }),
      );

      print("Login Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        // قراءة الـ JSON بالكامل
        final decodedBody = jsonDecode(response.body);

        // التعديل هنا: الدخول جوه 'data' الأول وبعدين 'token'
        UserSession.token = decodedBody['data']['token'];

        print(
          "Token Saved Successfully: $adminToken",
        ); // المفروض دلوقتي يطبع التوكن الطويل
        return true;
      }
      return false;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  // 2. Fetch Users
  // 2. Fetch Users
  Future<List<dynamic>?> getUsers({String role = ""}) async {
    // لو الـ role فاضي، هيضرب اللينك العام بتاع كل المستخدمين
    String endpoint = role.isEmpty ? "/admin/users" : "/admin/users/$role";
    print("🚀 Calling Endpoint: $endpoint");

    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {"Authorization": "Bearer $adminToken"},
      );

      print("✅ Status: ${response.statusCode}");
      print(
        "📦 Response: ${response.body}",
      ); // ده هيطبعلك شكل الداتا في الـ Console

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);

        // --- 1. لو السيرفر حاطط البيانات جوه 'data' ---
        if (decodedData['data'] != null) {
          var dataPart = decodedData['data'];

          // الحالة الأولى: لو الـ data عبارة عن لستة مباشرة (ده غالباً اللي بيحصل في All Users)
          if (dataPart is List) return dataPart;

          // الحالة التانية: لو الـ data متقسمة جوه مفتاح اسمه 'users'
          if (dataPart is Map && dataPart['users'] != null) {
            return dataPart['users'];
          }

          // الحالة التالتة: لو السيرفر مرجعهم متقسمين (دكاترة لوحدهم، مرضى لوحدهم)
          if (dataPart is Map) {
            List<dynamic> allUsersCombined = [];
            if (dataPart['patients'] != null)
              allUsersCombined.addAll(dataPart['patients']);
            if (dataPart['doctors'] != null)
              allUsersCombined.addAll(dataPart['doctors']);
            if (dataPart['caregivers'] != null)
              allUsersCombined.addAll(dataPart['caregivers']);

            if (allUsersCombined.isNotEmpty) return allUsersCombined;
          }
        }

        // --- 2. لو السيرفر باعت البيانات بره خالص من غير 'data' ---
        if (decodedData['users'] != null) return decodedData['users'];

        // --- 3. لو الرد نفسه عبارة عن لستة [ ] ---
        if (decodedData is List) return decodedData;

        return []; // لو السيرفر رد بـ 200 بس مفيش مستخدمين متسجلين
      }
      return null;
    } catch (e) {
      print("❌ Error fetching users: $e");
      return null;
    }
  }

  // 3. Add New User (POST)
  Future<bool> addUser(String role, Map<String, dynamic> userData) async {
    print("🚀 Attempting to add new $role...");
    print("📦 Data being sent: $userData"); // عشان نتأكد إن البيانات مبعوتة صح

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/admin/users/$role'),
        headers: {
          "Authorization": "Bearer $adminToken",
          "Content-Type": "application/json",
        },
        body: jsonEncode(userData),
      );

      print("✅ Add User Status Code: ${response.statusCode}");
      print(
        "📩 Server Response: ${response.body}",
      ); // ده أهم سطر، هيقولنا السيرفر زعلان من إيه!

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print("❌ Network Error while adding user: $e");
      return false;
    }
  }

  // 4. Update User Email (PATCH)
  Future<bool> updateEmail(String role, String userId, String newEmail) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/admin/users/$role/$userId/email'),
      headers: {
        "Authorization": "Bearer $adminToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"email": newEmail}),
    );
    return response.statusCode == 200;
  }

  // 5. Fetch Overview
  Future<Map<String, dynamic>?> getOverview() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/overview'),
        headers: {"Authorization": "Bearer $adminToken"},
      );
      print("✅ Overview Status: ${response.statusCode}");
      print("📦 Overview Response: ${response.body}");
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("❌ Error fetching overview: $e");
      return null;
    }
  }

  // 6. Patient Account Actions (Disable, Enable, Delete)
  Future<bool> updatePatientAccountAction(String userId, String action) async {
    print("🚀 Attempting to $action patient account $userId...");
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/admin/users/patient/$userId/account-action'),
        headers: {
          "Authorization": "Bearer $adminToken",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"action": action}),
      );
      print("✅ Account Action Status: ${response.statusCode}");
      print("📦 Response: ${response.body}");
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("❌ Error updating patient account: $e");
      return false;
    }
  }

  // Helper to extract List of logs dynamically from different backend formats
  List<dynamic>? _extractLogsList(dynamic decodedBody) {
    if (decodedBody == null) return null;
    if (decodedBody is List) return decodedBody;
    if (decodedBody is Map) {
      // 1. Check if 'logs' is a list directly
      if (decodedBody['logs'] is List) {
        return decodedBody['logs'];
      }
      // 2. Check if 'data' is a list
      if (decodedBody['data'] is List) {
        return decodedBody['data'];
      }
      // 3. If 'data' is a Map, look inside it
      if (decodedBody['data'] is Map) {
        final dataMap = decodedBody['data'] as Map;
        if (dataMap['logs'] is List) {
          return dataMap['logs'];
        }
        // Look for any list in the 'data' map (e.g., patientLogins, newPatients)
        for (var value in dataMap.values) {
          if (value is List) {
            return value;
          }
        }
      }
      // 4. Look for any list in the top level map values
      for (var value in decodedBody.values) {
        if (value is List) {
          return value;
        }
      }
    }
    return [decodedBody];
  }

  // 7. Get All Logs
  Future<List<dynamic>?> getLogs() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/logs'),
        headers: {"Authorization": "Bearer $adminToken"},
      );
      print("✅ Logs Status: ${response.statusCode}");
      print("📦 Logs Response: ${response.body}");
      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        return _extractLogsList(decodedBody);
      }
      return null;
    } catch (e) {
      print("❌ Error fetching logs: $e");
      return null;
    }
  }

  // 8. Get Patient Logins Logs
  Future<List<dynamic>?> getPatientLogins() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/logs/patient-logins'),
        headers: {"Authorization": "Bearer $adminToken"},
      );
      print("✅ Patient Logins Status: ${response.statusCode}");
      print("📦 Patient Logins Response: ${response.body}");
      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        return _extractLogsList(decodedBody);
      }
      return null;
    } catch (e) {
      print("❌ Error fetching patient logins logs: $e");
      return null;
    }
  }

  // 9. Get New Patients Logs
  Future<List<dynamic>?> getNewPatientsLogs() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/logs/new-patients'),
        headers: {"Authorization": "Bearer $adminToken"},
      );
      print("✅ New Patients Logs Status: ${response.statusCode}");
      print("📦 New Patients Logs Response: ${response.body}");
      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        return _extractLogsList(decodedBody);
      }
      return null;
    } catch (e) {
      print("❌ Error fetching new patients logs: $e");
      return null;
    }
  }
}
