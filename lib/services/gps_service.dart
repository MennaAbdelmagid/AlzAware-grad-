import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class GpsService {
  // Base API URL
  static const String baseUrl = 'http://56.228.63.146:5005/api/gps';

  // Function to fetch the last location
  Future<Map<String, dynamic>?> getLastLocation(String deviceId, String jwtToken) async {
    try {
      final url = Uri.parse('$baseUrl/last?device_id=$deviceId');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $jwtToken',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Error fetching last location: ${response.statusCode}');
        debugPrint('Server Response Body (Last Location): ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception in getLastLocation: $e');
      return null;
    }
  }

  // Function to fetch the location history
  Future<List<dynamic>?> getHistory(String deviceId, String from, String to, String jwtToken) async {
    try {
      final url = Uri.parse('$baseUrl/history?device_id=$deviceId&from=$from&to=$to');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $jwtToken',
        },
      );

      if (response.statusCode == 200) {
        // Assuming the response is a JSON list of locations
        return json.decode(response.body); 
      } else {
        debugPrint('Error fetching history: ${response.statusCode}');
        debugPrint('Server Response Body (History): ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception in getHistory: $e');
      return null;
    }
  }
}