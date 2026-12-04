import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/doctor/pages/doctor_dashboard_page.dart';
import 'package:grad3/models/doctor_model.dart';
import 'package:grad3/models/user_session.dart';
import 'package:grad3/services/doctor_service.dart';

//add the confirm password field.

class SignUpD extends StatefulWidget {
  const SignUpD({Key? key}) : super(key: key);

  @override
  State<SignUpD> createState() => _SignUpDState();
}

class _SignUpDState extends State<SignUpD> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final specializationController = TextEditingController();
  final ageController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final clinicController = TextEditingController();

  String? selectedGender;

  // ---------- NAV ----------
  void nextPage() {
    if (currentPage < 8) {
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

  bool isValidAge(String age) {
    final v = int.tryParse(age);
    return v != null && v >= 25 && v <= 80;
  }

  String? passwordValidator(String value) {
    if (value.isEmpty) return "Password is required";
    if (value.length < 5) return "At least 5 characters";
    return null;
  }

  // ---------- SUBMIT ----------
  Future<void> submit() async {
    final doctor = DoctorModel(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
      phone: phoneController.text,
      city: cityController.text,
      clinicAddress: clinicController.text,
      specialization: specializationController.text,
      gender: selectedGender!,
      age: int.parse(ageController.text),
    );

    final success = await DoctorService.registerDoctor(doctor);

    if (success) {
      UserSession.name = doctor.name;
      UserSession.role = "doctor";

      await showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text("Success"),
          content: Text("Doctor registered successfully"),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DoctorDashboardPage(userData: {"name": doctor.name})),
      );
    } else {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text("Error"),
          content: Text("Registration failed"),
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    specializationController.dispose();
    ageController.dispose();
    phoneController.dispose();
    cityController.dispose();
    clinicController.dispose();
    _pageController.dispose();
    super.dispose();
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
                children: List.generate(9, (index) {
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
                  _input("Name", "Doctor name", nameController),
                  _input("Email", "Email address", emailController),
                  _input("Password", "Create password",
                      passwordController, isPassword: true),
                  _input("Specialization", "e.g. General",
                      specializationController),
                  _input("Age", "Age", ageController,
                      keyboard: TextInputType.number),
                  _genderPage(),
                  _input("Phone", "Phone number", phoneController,
                      keyboard: TextInputType.phone),
                  _input("City", "City", cityController),
                  _input("Clinic Address", "Clinic / Hospital",
                      clinicController, isLast: true),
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
    TextInputType keyboard = TextInputType.text,
  }) {
    String? errorText;

    if (controller.text.isEmpty) {
      errorText = "This field is required";
    } else if (title == "Email" && !isValidEmail(controller.text)) {
      errorText = "Invalid email";
    } else if (title == "Password") {
      errorText = passwordValidator(controller.text);
      if (errorText == null &&
          confirmPasswordController.text.isNotEmpty &&
          confirmPasswordController.text != passwordController.text) {
        errorText = "Passwords do not match";
      }
    } else if (title == "Phone" && !isValidPhone(controller.text)) {
      errorText = "Invalid phone number";
    } else if (title == "Age" && !isValidAge(controller.text)) {
      errorText = "Enter valid age (25–80)";
    }

    Widget field = TextField(
      controller: controller,
      obscureText: isPassword ? _obscurePassword : false,
      keyboardType: keyboard,
      inputFormatters: title == "Phone"
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      onChanged: (_) => setState(() {}),
      decoration: _inputDecoration(hint, errorText).copyWith(
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.red,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              )
            : null,
      ),
    );

    bool canProceed = errorText == null;

    if (title == "Password") {
      final confirmError = confirmPasswordController.text.isEmpty
          ? "Confirm password is required"
          : (confirmPasswordController.text != passwordController.text
              ? "Passwords do not match"
              : null);

      field = Column(
        children: [
          field,
          const SizedBox(height: 12),
          TextField(
            controller: confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            onChanged: (_) => setState(() {}),
            decoration: _inputDecoration(
              "Confirm password",
              confirmError,
            ).copyWith(
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.red,
                ),
                onPressed: () {
                  setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  );
                },
              ),
            ),
          ),
        ],
      );
      canProceed = errorText == null && confirmError == null;
    }

    return _pageLayout(
      title,
      field,
      canProceed,
      isLast,
    );
  }

  // ---------- GENDER PAGE ----------
  Widget _genderPage() {
    return _pageLayout(
      "Gender",
      Wrap(
        spacing: 12,
        children: ["male", "female"].map((g) {
          final selected = selectedGender == g;
          return ChoiceChip(
            label: Text(g),
            selected: selected,
            selectedColor: kTextPrimary,
            labelStyle: TextStyle(
              color: selected ? kPrimary : kTextPrimary,
            ),
            onSelected: (_) => setState(() => selectedGender = g),
          );
        }).toList(),
      ),
      selectedGender != null,
      false,
    );
  }

  // ---------- LAYOUT ----------
  Widget _pageLayout(
      String title, Widget field, bool canProceed, bool isLast) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary)),
          const SizedBox(height: 20),
          field,
          const SizedBox(height: 40),
          Row(
            children: [
              if (currentPage != 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: prevPage,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kTextPrimary),
                    ),
                    child: const Text("Back",
                        style: TextStyle(color: kTextPrimary)),
                  ),
                ),
              if (currentPage != 0) const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      canProceed ? (isLast ? submit : nextPage) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccent,
                    disabledBackgroundColor: kSecondary,
                  ),
                  child: Text(isLast ? "Submit" : "Next"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, String? error) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: kSecondary,
      errorText: error,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
