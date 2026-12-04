import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

class ChatService {
  static const String baseUrl = 'http://56.228.63.146:5005';
  static const String textChatEndpoint = '/chat/ask';
  static const String voiceChatEndpoint = '/chat/voice';

  /// Send a text message to the chatbot
  Future<Map<String, dynamic>> sendTextMessage(
    String message,
    String token,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$textChatEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'message': message,
        }),
      );

      debugPrint('Text Chat Response Status: ${response.statusCode}');
      debugPrint('Text Chat Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'error': response.body.isNotEmpty
              ? jsonDecode(response.body)['message'] ?? 'Failed to get response'
              : 'Failed to get response from server',
        };
      }
    } catch (e) {
      debugPrint('Text Chat Error: $e');
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Send a voice message (audio file) to the chatbot
  Future<Map<String, dynamic>> sendVoiceMessage(
    File audioFile,
    String token,
  ) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl$voiceChatEndpoint'),
      );

      // Add authorization header
      request.headers['Authorization'] = 'Bearer $token';

      // Add audio file
      request.files.add(
        await http.MultipartFile.fromPath('audio', audioFile.path),
      );

      debugPrint('Sending voice message: ${audioFile.path}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Voice Chat Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Save the MP3 response to a temporary file
        final tempDir = await getTemporaryDirectory();
        final responseFile = File('${tempDir.path}/response_${DateTime.now().millisecondsSinceEpoch}.mp3');
        await responseFile.writeAsBytes(response.bodyBytes);

        return {
          'success': true,
          'audioPath': responseFile.path,
        };
      } else {
        return {
          'success': false,
          'error': 'Failed to get voice response from server',
        };
      }
    } catch (e) {
      debugPrint('Voice Chat Error: $e');
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
}
