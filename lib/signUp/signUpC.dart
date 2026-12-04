import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grad3/Caregiver/home_caregiver.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/models/caregiver_model.dart';
import 'package:grad3/models/user_session.dart';
import 'package:grad3/services/caregiver_service.dart';
import 'package:grad3/sign_in.dart'; 

//add the confirm password field.

class SignUpC extends StatefulWidget {
  const SignUpC({Key? key}) : super(key: key);

  @override
  State<SignUpC> createState() => _SignUpCState();
}

class _SignUpCState extends State<SignUpC> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();
  final relationController = TextEditingController();

  // ---------- NAV ----------
  void nextPage() {
    if (currentPage < 6) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void prevPage() {
    if (currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // ---------- VALIDATORS ----------
  bool isValidEmail(String email) =>
      RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);

  bool isValidPhone(String phone) =>
      RegExp(r'^(010|011|012|015)\d{8}$').hasMatch(phone);

  String? passwordValidator(String value) {
    if (value.isEmpty) return "Password is required";
    if (value.length < 5) return "At least 5 characters";
    return null;
  }

  // ---------- SUBMIT ----------
 Future<void> submit() async {
  final caregiver = CaregiverModel(
    name: nameController.text.trim(),
    email: emailController.text.trim(),
    password: passwordController.text.trim(),
    phone: phoneController.text.trim(),
    city: cityController.text.trim(),
    address: addressController.text.trim(),
    relation: relationController.text.trim(),
  );

  final result = await CaregiverService.registerCaregiver(caregiver);
  final success = result['success'] == true;

  if (success) {

    // ✅ SAVE SESSION DATA HERE
    UserSession.name = caregiver.name;
    UserSession.role = "caregiver";
    // If backend returns token later:
    // UserSession.token = tokenFromResponse;

    await showDialog(
      context: context,
      builder: (_) => const AlertDialog(
        title: Text("Success"),
        content: Text("Caregiver registered successfully"),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeCaregiver()),
    );
  } else {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(
          result['error']?.toString() ?? "Registration failed",
        ),
      ),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Progress dots
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(7, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: currentPage >= index
                          ? kTextPrimary
                          : kSecondary,
                    ),
                  );
                }),
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => currentPage = i),
                children: [
                  _input("Name", "Full name", nameController),
                  _input("Email", "Email address", emailController),
                  _input("Password", "Create password",
                      passwordController,
                      isPassword: true),
                  _input("Phone", "Phone number", phoneController),
                  _input("City", "City", cityController),
                  _input("Address", "Address", addressController),
                  _input("Relation", "Relation to patient",
                      relationController,
                      isLast: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- INPUT PAGE ----------
  Widget _input(
    String title,
    String hint,
    TextEditingController controller, {
    bool isPassword = false,
    bool isLast = false,
  }) {
    String? errorText;

    if (title == "Email") {
      if (controller.text.isEmpty) {
        errorText = "Email is required";
      } else if (!isValidEmail(controller.text)) {
        errorText = "Invalid email";
      }
    } else if (title == "Password") {
      errorText = passwordValidator(controller.text);
      if (errorText == null &&
          confirmPasswordController.text.isNotEmpty &&
          confirmPasswordController.text != passwordController.text) {
        errorText = "Passwords do not match";
      }
    } else if (title == "Phone") {
      if (controller.text.isEmpty) {
        errorText = "Phone is required";
      } else if (!isValidPhone(controller.text)) {
        errorText = "Invalid Egyptian phone number";
      }
    } else {
      if (controller.text.isEmpty) {
        errorText = "This field is required";
      }
    }

    bool canProceed = errorText == null;
    final isPasswordStep = title == "Password";

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                obscureText: isPassword ? _obscurePassword : false,
                keyboardType: title == "Phone"
                    ? TextInputType.phone
                    : title == "Email"
                        ? TextInputType.emailAddress
                        : TextInputType.text,
                inputFormatters: title == "Phone"
                    ? [FilteringTextInputFormatter.digitsOnly]
                    : null,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: hint,
                  filled: true,
                  fillColor: kSecondary,
                  errorText: errorText,
                  suffixIcon: isPassword
                      ? IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            setState(
                              () => _obscurePassword = !_obscurePassword,
                            );
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (isPasswordStep) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: "Confirm password",
                    filled: true,
                    fillColor: kSecondary,
                    errorText: confirmPasswordController.text.isEmpty
                        ? "Confirm password is required"
                        : (confirmPasswordController.text !=
                                passwordController.text
                            ? "Passwords do not match"
                            : null),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(
                          () =>
                              _obscureConfirmPassword = !_obscureConfirmPassword,
                        );
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 40),
              Column(
                children: [
                  Row(
                    children: [
                      if (currentPage != 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: prevPage,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: kTextPrimary),
                            ),
                            child: const Text(
                              "Back",
                              style: TextStyle(color: kTextPrimary),
                            ),
                          ),
                        ),
                      if (currentPage != 0) const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: (isPasswordStep
                                  ? canProceed &&
                                      confirmPasswordController.text.isNotEmpty &&
                                      confirmPasswordController.text ==
                                          passwordController.text
                                  : canProceed)
                              ? (isLast ? submit : nextPage)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kAccent,
                            disabledBackgroundColor: kSecondary,
                          ),
                          child: Text(
                            isLast ? "Submit" : "Next",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        if (currentPage != 0)
          Positioned(
            top: 10,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: kTextPrimary),
              onPressed: prevPage,
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    cityController.dispose();
    addressController.dispose();
    relationController.dispose();
    _pageController.dispose();
    super.dispose();
  }
}
