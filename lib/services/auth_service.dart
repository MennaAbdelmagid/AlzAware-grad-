import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
// import '../data/mock_data.dart';

class AuthService {
  static const String baseUrl = 'http://56.228.63.146:5005';
  static const String loginEndpoint = '/auth/login';


// -------------------- LOGIN --------------------
Future<Map<String, dynamic>> login(String identifier, String password) async {
  try {
    final cleanIdentifier = identifier.trim();
    final cleanPassword = password.trim();
    debugPrint('Attempting login for: $cleanIdentifier');

    // Some backends expect `username`, others expect `email`.
    // Try both to avoid false "invalid credentials" from field-name mismatch.
    final attempts = <Map<String, dynamic>>[
      {'username': cleanIdentifier, 'password': cleanPassword},
      {'email': cleanIdentifier, 'password': cleanPassword},
    ];

    Map<String, dynamic>? lastFailure;

    for (final payload in attempts) {
      final response = await http.post(
        Uri.parse('$baseUrl$loginEndpoint'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      debugPrint('API Response Status: ${response.statusCode}');
      debugPrint('API Response Body: ${response.body}');
      if (response.statusCode == 307 || response.statusCode == 308 || response.statusCode == 301 || response.statusCode == 302) {
        debugPrint('Redirect Location: ${response.headers['location']}');
      }

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);
        final dynamic dataDynamic = decoded['data'];
        final Map<String, dynamic> dataField = dataDynamic is Map<String, dynamic>
            ? dataDynamic
            : <String, dynamic>{};
        return {
          'success': true,
          'data': dataField,
          'raw': decoded,
        };
      }

      String errorMsg;
      try {
        final errDecoded = jsonDecode(response.body);
        errorMsg = errDecoded['message']?.toString() ??
            errDecoded['error']?.toString() ??
            'Login failed';
      } catch (_) {
        errorMsg = 'Login failed (server returned ${response.statusCode})';
      }

      lastFailure = {'success': false, 'error': errorMsg};

      // For server-side errors, don't retry with another payload format.
      if (response.statusCode >= 500) {
        break;
      }
    }

    return lastFailure ?? {'success': false, 'error': 'Login failed'};
  } catch (e) {
    debugPrint('Login Error: $e');
    return {
      'success': false,
      'error': 'Network error: ${e.toString()}',
    };
  }
}



// -------------------- FORGOT PASSWORD --------------------
  static const String forgetPasswordEndpoint = '/auth/forgetpassword';

Future<Map<String, dynamic>> forgetPassword(
    String email, String role) async {
  try {
    debugPrint('Sending forgot password request for: $email');

    final uri = Uri(
  scheme: 'http',
  host: '56.228.63.146',
  port: 5005,
  path: '/auth/forgetpassword', // note the leading slash
);


    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'role': role,
      }),
    );

    debugPrint('Forgot Password Status: ${response.statusCode}');
    debugPrint('Forgot Password Body: ${response.body}');

    if (response.statusCode == 200) {
      return {
        'success': true,
        'data': response.body.isNotEmpty
            ? jsonDecode(response.body)
            : {'message': 'Reset link sent successfully'},
      };
    } else {
      return {
        'success': false,
        'error': response.body.isNotEmpty
            ? jsonDecode(response.body)['message'] ??
                'Failed to send reset link'
            : 'Failed to send reset link',
      };
    }
  } catch (e) {
    debugPrint('Forgot Password Error: $e');
    return {
      'success': false,
      'error': 'Network error: ${e.toString()}',
    };
  }
    }



// -------------------- RESET PASSWORD --------------------
static const String resetPasswordEndpoint = '/auth/resetpassword';

Future<Map<String, dynamic>> resetPassword({
  required String token,
  required String password,
  required String confirm_password,
}) async {
  try {
    debugPrint('Attempting password reset with token');

    final response = await http.post(
      Uri.parse('$baseUrl$resetPasswordEndpoint'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'token': token,
        'password': password,
        'confirm_password': confirm_password,
      }),
    );

    debugPrint('Reset Password Status: ${response.statusCode}');
    debugPrint('Reset Password Body: ${response.body}');

    if (response.statusCode == 200) {
      return {
        'success': true,
        'data': response.body.isNotEmpty
            ? jsonDecode(response.body)
            : {'message': 'Password reset successful'},
      };
    } else {
      return {
        'success': false,
        'error': response.body.isNotEmpty
            ? jsonDecode(response.body)['message'] ??
                'Password reset failed'
            : 'Password reset failed',
      };
    }
  } catch (e) {
    debugPrint('Reset Password Error: $e');
    return {
      'success': false,
      'error': 'Network error: ${e.toString()}',
    };
  }
}

// -------------------- CHANGE PASSWORD --------------------
Future<Map<String, dynamic>> changePassword({
  required String token,
  required String currentPassword,
  required String newPassword,
  required String confirmPassword,
}) async {
  try {
    final url = Uri.parse('$baseUrl/auth/updatemypassword');

    final response = await http.patch(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // 🔥 VERY IMPORTANT
      },
      body: jsonEncode({
        'current_password': currentPassword,
        'password': newPassword,
        'confirm_password': confirmPassword,
      }),
    );

    debugPrint('Change Password Status: ${response.statusCode}');
    debugPrint('Change Password Body: ${response.body}');

    if (response.statusCode == 200) {
      return {
        'success': true,
        'data': jsonDecode(response.body),
      };
    } else {
      return {
        'success': false,
        'error': response.body.isNotEmpty
            ? jsonDecode(response.body)['message'] ?? 'Failed to update password'
            : 'Failed to update password',
      };
    }
  } catch (e) {
    return {
      'success': false,
      'error': 'Network error: ${e.toString()}',
    };
  }
}

}
