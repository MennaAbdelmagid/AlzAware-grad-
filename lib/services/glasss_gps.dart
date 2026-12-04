import 'package:http/http.dart' as http;
import 'dart:convert';

class GlassGpsService {
  // Using the specific endpoint you provided
  final String endpoint = "http://56.228.63.146:5005/api/gps/last?device_id=AlzWare-Pi";

  Future<Map<String, dynamic>?> fetchGlassLocation() async {
    try {
      final response = await http.get(Uri.parse(endpoint));

      if (response.statusCode == 200) {
        // Assuming the backend returns JSON like {"latitude": 30.0, "longitude": 31.2}
        return jsonDecode(response.body);
      } else {
        print("Backend Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Connection Failed: $e");
      return null;
    }
  }
}