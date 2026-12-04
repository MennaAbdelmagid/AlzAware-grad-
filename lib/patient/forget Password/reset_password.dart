import 'package:flutter/material.dart';
import 'package:grad3/services/auth_service.dart';
import 'package:grad3/sign_in.dart';

//add the red eye icon to show/hide password.

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();
  final AuthService _authService = AuthService();

  bool isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? token;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // 1. Extract the token from the arguments passed by main.dart
    final args = ModalRoute.of(context)?.settings.arguments;
    
    if (args is Uri) {
      // If you passed the whole Uri object
      token = args.queryParameters['token'];
    } else if (args is String) {
      // If you passed just the token string
      token = args;
    }
    
    if (token != null) {
      debugPrint("Token loaded into UI: $token");
    }
  }

  Future<void> _resetPassword() async {
    final password = passwordController.text.trim();
    final confirm = confirmController.text.trim();

    if (token == null) {
      _showMessage("Error: No reset token found. Please use the link from your email.");
      return;
    }

    if (password.isEmpty || confirm.isEmpty) {
      _showMessage("Please fill all fields");
      return;
    }
    
    if (password != confirm) {
      _showMessage("Passwords do not match");
      return;
    }

    setState(() => isLoading = true);

    // 2. This sends the ACTUAL POST request your server wants
    final result = await _authService.resetPassword(
      token: token!,
      password: password,
      confirm_password: confirm,
    );

    if (!mounted) return;
    setState(() => isLoading = false);

    if (result['success']) {
      _showMessage("Password reset successful ✅");
      // After reset, always go to Sign In.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SignInScreen()),
        (route) => false,
      );
    } else {
      _showMessage(result['error'] ?? "Failed to reset password");
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create New Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView( // Added to prevent overflow on small screens
          child: Column(
            children: [
              if (token == null)
                const Center(
                  child: Text("Waiting for a valid reset link...",
                      style: TextStyle(fontSize: 16, color: Colors.red)),
                )
              else ...[
                const Text("Set your new account password",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                TextField(
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: "New Password",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: confirmController,
                  obscureText: _obscureConfirmPassword,
                  decoration: InputDecoration(
                    labelText: "Confirm New Password",
                    prefixIcon: const Icon(Icons.lock_reset),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(
                          () => _obscureConfirmPassword =
                              !_obscureConfirmPassword,
                        );
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _resetPassword,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Update Password"),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}