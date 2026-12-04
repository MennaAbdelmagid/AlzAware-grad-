import 'dart:convert';
import 'package:grad3/models/todo_model.dart';
import 'package:grad3/models/user_session.dart';
import 'package:http/http.dart' as http;

class TodoService {
  static const String _baseUrl = 'http://56.228.63.146:5005';

  static Map<String, String> _headers() {
    final token = UserSession.token;
    if (token == null || token.isEmpty) {
      throw Exception('No auth token found. Please sign in again.');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

 static Future<List<Todo>> getTodos(String patientId) async {
  final headers = _headers();
  final res = await http.get(
    Uri.parse("$_baseUrl/user/todos/patient/$patientId"),
    headers: headers,
  );

  if (res.statusCode != 200) return [];

  final decoded = jsonDecode(res.body);
  
  // 👉 THE FIX: Access decoded["data"]["todos"]
  final dataObject = decoded["data"];
  if (dataObject == null) return [];

  final listData = dataObject["todos"]; // Grab the actual list

  if (listData is List) {
    return listData.map((e) => Todo.fromJson(e)).toList();
  }

  return [];
}

  static Future<void> addTodo({
  required String title,
  required String description,
  required DateTime dueDate, 
  required String patientId,
  required String role,
}) async {
  final headers = _headers();

  final Map<String, dynamic> body = {
    "title": title,
    "description": description,
    "due_date": dueDate.toIso8601String().split('.').first,
  };

  if (role == "caregiver") {
    body["patient_id"] = patientId;
  }

  final response = await http.post(
    Uri.parse("$_baseUrl/user/todos"),
    headers: headers,
    body: jsonEncode(body),
  );

  print("--- Add Todo API Response ---");
  print("Status Code: ${response.statusCode}");
  print("Response Body: ${response.body}");
  print("-----------------------------");

 if (response.statusCode != 200 && response.statusCode != 201) {
    throw Exception('Failed to add todo: ${response.body}');
  }
}

static Future<void> updateTodo({
  required String todoId,
  required String title,
  required String description,
  required DateTime dueDate,
  required bool isDone,
  required String patientId,
  required String role,
}) async {
  final headers = _headers();
  final Map<String, dynamic> body = {
    "title": title,
    "description": description,
    "due_date": dueDate.toIso8601String().split('.').first,
    "is_done": isDone,
  };

  if (role == "caregiver") {
    body["patient_id"] = patientId;
  }

  final response = await http.patch(
    Uri.parse("$_baseUrl/user/todos/$todoId"),
    headers: headers,
    body: jsonEncode(body),
  );

  // --- PRINT UPDATE RESPONSE ---
  print("--- Update Todo Response ---");
  print("ID: $todoId");
  print("Status: ${response.statusCode}");
  print("Body: ${response.body}");
  print("----------------------------");

  if (response.statusCode != 200) {
    throw Exception("Update failed: ${response.body}");
  }
}

static Future<void> deleteTodo(String todoId, String patientId, String role) async {
  final headers = _headers();
  
  // Construct URL with query parameter for caregivers
  String url = "$_baseUrl/user/todos/$todoId";
  if (role == "caregiver") {
    url += "?patient_id=$patientId";
  }

  final response = await http.delete(
    Uri.parse(url),
    headers: headers,
  );

  // --- PRINT DELETE RESPONSE ---
  print("--- Delete Todo Response ---");
  print("URL: $url");
  print("Status: ${response.statusCode}");
  print("Body: ${response.body}");
  print("----------------------------");

  if (response.statusCode != 200 && response.statusCode != 204) {
    throw Exception("Delete failed: ${response.body}");
  }
}
}

