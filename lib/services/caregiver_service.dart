import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/caregiver_model.dart';

class CaregiverService {
  static const String _baseUrl = "http://56.228.63.146:5005";

  static Future<Map<String, dynamic>> registerCaregiver(CaregiverModel caregiver) async {
    // ... your existing registration logic ...
    return {"success": true}; // Simplified for brevity
  }
}

class TodoService {
  final String baseUrl = "http://56.228.63.146:5005/user/todos";
  final String token;

  TodoService(this.token);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Future<List<dynamic>> getTasks(String patientId) async {
    final response = await http.get(Uri.parse('$baseUrl/patient/$patientId'), headers: _headers);
    return response.statusCode == 200 ? json.decode(response.body) : [];
  }

  Future<bool> createTask(Map<String, dynamic> data) async {
    final response = await http.post(Uri.parse(baseUrl), headers: _headers, body: json.encode(data));
    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<bool> updateTask(String todoId, Map<String, dynamic> data) async {
    final response = await http.patch(Uri.parse('$baseUrl/$todoId'), headers: _headers, body: json.encode(data));
    return response.statusCode == 200;
  }

  Future<bool> deleteTask(String todoId) async {
    final response = await http.delete(Uri.parse('$baseUrl/$todoId'), headers: _headers);
    return response.statusCode == 200 || response.statusCode == 204;
  }
}