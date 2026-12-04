import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:grad3/models/user_session.dart';

class TrainingService {
  // API endpoint for triggering model training
  static const String trainingEndpoint =
      'http://13.48.209.2:5001/trigger_model_training_s9a7g3f4d8j1k';

  /// Triggers model training on the server.
  ///
  /// [token] – the caregiver's JWT token. If omitted, falls back to
  /// [UserSession.token]. Returns an error map if no token is available.
  ///
  /// Returns a map with 'success' boolean and 'message' string.
  Future<Map<String, dynamic>> triggerModelTraining({String? token}) async {
    // Resolve token: prefer the explicitly-supplied value, then the global session.
    final resolvedToken = token ?? UserSession.token;
    if (resolvedToken == null || resolvedToken.isEmpty) {
      return {
        'success': false,
        'message': '❌ Authentication error: No caregiver token found. Please log in again.',
        'statusCode': 401,
      };
    }

    try {
      print('\n=== TRIGGERING MODEL TRAINING ===');
      print('Endpoint: $trainingEndpoint');
      print('Token (first 20 chars): ${resolvedToken.substring(0, resolvedToken.length.clamp(0, 20))}...');

      final headers = {
        'Authorization': 'Bearer $resolvedToken',
        'Content-Type': 'application/json',
      };

      print('Headers being sent: $headers');

      // Only use POST (GET returns 405 Method Not Allowed)
      final response = await http
          .post(Uri.parse(trainingEndpoint), headers: headers)
          .timeout(
            const Duration(seconds: 60),
            onTimeout: () {
              throw TimeoutException(
                'Request timed out after 60 seconds. Server may be processing training or unreachable.',
              );
            },
          );

      print('Response status: ${response.statusCode}');

      print('\n=== TRAINING RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Headers: ${response.headers}');
      print('Response Body: ${response.body}');
      print('==========================\n');

      // Consider 200-299 as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final message = response.body.isNotEmpty
            ? response.body
            : 'Model training triggered successfully!';
        return {
          'success': true,
          'message': message,
          'statusCode': response.statusCode,
        };
      } else {
        // Parse error message - remove HTML tags if present
        String errorMsg = response.body.isNotEmpty
            ? _cleanHtmlResponse(response.body)
            : 'Server returned status ${response.statusCode}';

        // Add user-friendly error messages
        if (response.statusCode == 401 || response.statusCode == 403) {
          errorMsg =
              '❌ Unauthorized (${response.statusCode})\n\n'
              'The server rejected your Caregiver token.\n\n'
              'Please try:\n'
              '1. Log out and log in again to refresh your session token.\n'
              '2. Contact support if the problem persists.';
        } else if (response.statusCode == 405) {
          errorMsg =
              '❌ Method Not Allowed (405)\n\n'
              'The server does not accept this HTTP method.';
        }

        return {
          'success': false,
          'message': errorMsg,
          'statusCode': response.statusCode,
        };
      }
    } catch (e, stackTrace) {
      print('\n❌ ERROR triggering model training ❌');
      print('Error Type: ${e.runtimeType}');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('====================================\n');

      String errorMessage = 'Network error: $e';
      if (e.toString().contains('TimeoutException')) {
        errorMessage =
            '⏱️ Request timed out after 60 seconds.\n\nPossible reasons:\n';
        // '1. Server is not running - Ask your friend to start the server\n'
        // '2. Server is processing training (may take time)\n'
        // '3. Network/firewall blocking connection\n'
        // '4. Server IP address changed';
      } else if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        errorMessage =
            '❌ Cannot connect to server.\n\n'
            'The server at $trainingEndpoint is not reachable.\n\n'
            'Please ask your friend to:\n'
            '1. Make sure the server is running\n'
            '2. Check if the server is accessible from the internet\n'
            '3. Verify the IP address and port are correct';
      } else if (e.toString().contains('Failed host lookup')) {
        errorMessage =
            '❌ Cannot resolve server address.\n\n'
            'The server IP address $trainingEndpoint cannot be found.\n'
            'Please verify the server is running and the address is correct.';
      }

      return {'success': false, 'message': errorMessage, 'statusCode': null};
    }
  }

  /// Cleans HTML responses to extract readable text
  String _cleanHtmlResponse(String html) {
    // Remove HTML tags
    String cleaned = html.replaceAll(RegExp(r'<[^>]*>'), '');
    // Decode HTML entities
    cleaned = cleaned
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    // Remove extra whitespace
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned;
  }
}
