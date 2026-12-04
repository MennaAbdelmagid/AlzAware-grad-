import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:grad3/services/auth_service.dart';

//change the drop down menu to a radio button

class EnterEmailScreen extends StatefulWidget {
  const EnterEmailScreen({Key? key}) : super(key: key);

  @override
  State<EnterEmailScreen> createState() => _EnterEmailScreenState();
}

class _EnterEmailScreenState extends State<EnterEmailScreen> {
  final TextEditingController emailController = TextEditingController();

  String selectedRole = "patient"; // default role
  bool isLoading = false;
  final AuthService _authService = AuthService();



  Future<void> forgetPassword() async {
  final email = emailController.text.trim();

  // Validation
  if (email.isEmpty) {
    showMessage("Please enter your email");
    return;
  }

  setState(() {
    isLoading = true;
  });

  try {
    final authService = AuthService();

    final result = await _authService.forgetPassword(
      email,
      selectedRole,
    );

    if (!mounted) return; // prevents context crash

    if (result['success']) {
      showMessage("If your account exists, you will recieve an email. 📧");
      emailController.clear();
    } else {
      showMessage(result['error'] ?? "Failed to send reset link");
    }
  } catch (e) {
    showMessage("Network error. Please try again.");
  }

  if (mounted) {
    setState(() {
      isLoading = false;
    });
  }
}


  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Forgot Password"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            const Text(
              "Enter your email to receive a reset link",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            // 📧 Email Field
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),

            const SizedBox(height: 20),

            // 👤 Role Dropdown
            DropdownButtonFormField<String>(
              value: selectedRole,
              decoration: const InputDecoration(
                labelText: "Role",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              items: const [
                DropdownMenuItem(
                  value: "patient",
                  child: Text("Patient"),
                ),
                DropdownMenuItem(
                  value: "doctor",
                  child: Text("Doctor"),
                ),
                DropdownMenuItem(
                  value: "caregiver",
                  child: Text("Caregiver"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedRole = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            // 🚀 Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : forgetPassword,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Send Reset Link",
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
