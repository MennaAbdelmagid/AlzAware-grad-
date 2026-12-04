import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/models/patient_model.dart';
import 'package:grad3/services/patient_service.dart';
import 'package:grad3/sign_in.dart';

//add the confirm password field.

class SignUpP extends StatefulWidget {
  const SignUpP({super.key});

  @override
  State<SignUpP> createState() => _SignUpPState();
}

class _SignUpPState extends State<SignUpP> {
  final PageController _pageController = PageController();
  int currentPage = 0;

bool isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;



  // Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final ageController = TextEditingController();
  final locationController = TextEditingController();
  final hospitalController = TextEditingController();
  final doctorIdController = TextEditingController();
  final caregiverIdController = TextEditingController();
  final otherDiseaseController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();

  // Gender
  String? selectedGender;

  // Chronic disease
  final List<String> chronicOptions = [
    "None",
    "Diabetes",
    "Hypertension",
    "Heart Disease",
    "Asthma",
    "Arthritis",
    "Other",
  ];
  List<String> selectedDiseases = [];

 // ---------- PAGE VALIDATION ----------
  bool validateCurrentPage() {
  switch (currentPage) {
    case 0:
      return nameController.text.isNotEmpty;

    case 1:
      return isValidEmail(emailController.text);

    case 2:
      return passwordValidator(passwordController.text) == null &&
          confirmPasswordController.text.isNotEmpty &&
          confirmPasswordController.text == passwordController.text;

    case 3:
      return isValidPhone(phoneController.text);

    case 4:
      return isValidAge(ageController.text);

    case 5:
      return selectedGender != null;

    case 6:
      return selectedDiseases.isNotEmpty &&
          (!selectedDiseases.contains("Other") ||
              otherDiseaseController.text.isNotEmpty);

    case 7:
      return cityController.text.isNotEmpty;

    case 8:
      return locationController.text.isNotEmpty;

    case 9:
      return hospitalController.text.isNotEmpty;

    case 10:
      return doctorIdController.text.isNotEmpty;

    case 11:
      return caregiverIdController.text.isNotEmpty;

    default:
      return true;
  }
}

  // ---------- NAVIGATION ----------
  void nextPage() {
    if (currentPage < 11) {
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

  bool isValidAge(String age) {
    final int? value = int.tryParse(age);
    return value != null && value >= 30 && value <= 120;
  }

  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) return "Password is required";
    if (value.length < 5) return "Password must be at least 5 characters";
    return null;
  }

  bool isValidPhone(String phone) {
    final regex = RegExp(r'^(010|011|012|015)\d{8}$');
    return regex.hasMatch(phone);
  }

  Future<void> submitForm() async {
  setState(() => isLoading = true);

  final patient = Patient(
    name: nameController.text.trim(),
    patientId: '', // Backend will assign ID
    email: emailController.text.trim(),
    age: int.parse(ageController.text),
    gender: selectedGender!,
    password: passwordController.text.trim(),
    phone: phoneController.text.trim(),
    city: cityController.text.trim(),
    address: locationController.text.trim(),
    hospitalAddress: hospitalController.text.trim(),
    doctorId: doctorIdController.text.trim(),
    caregiverId: caregiverIdController.text.trim(),
    chronicDiseases: selectedDiseases.contains("Other")
        ? otherDiseaseController.text.trim()
        : selectedDiseases.join(", "),
  );

  try {
    bool success = await PatientService.registerPatient(
      patient,
      passwordController.text.trim(),
    );

    if (!mounted) return;

if (success) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Success"),
      content: const Text("Registration completed successfully."),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => SignInScreen(),
              ),
            );
          },
          child: const Text("OK"),
        ),
      ],
    ),
  );
}
else {
      // 🔥 THIS WAS MISSING
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text("Registration Failed"),
          content: Text("Backend rejected the data. Check console logs."),
        ),
      );
    }
  } catch (e) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(e.toString()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  } finally {
    if (mounted) {
      setState(() => isLoading = false);
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicators
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(12, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: currentPage >= index ? kTextPrimary : kSecondary,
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
                  _buildInputPage(
                      title: "Name",
                      hint: "Enter your full name",
                      controller: nameController),
                  _buildInputPage(
                      title: "Email",
                      hint: "Enter your email",
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress),
                  _buildInputPage(
                      title: "Password",
                      hint: "Create a password",
                      controller: passwordController,
                      isPassword: true),
                  _buildInputPage(
                      title: "Phone Number",
                      hint: "Enter your phone number",
                      controller: phoneController,
                      keyboardType: TextInputType.phone),
                  _buildInputPage(
                      title: "Age",
                      hint: "Enter your age",
                      controller: ageController,
                      keyboardType: TextInputType.number),
                  _buildGenderPage(),
                  _buildChronicDiseasePage(),
                  _buildInputPage(
                      title: "City",
                      hint: "Enter your city",
                      controller: cityController),
                  _buildInputPage(
                      title: "Address",
                      hint: "Enter your Address",
                      controller: locationController),
                  _buildInputPage(
                      title: "Hospital",
                      hint: "Preferred hospital",
                      controller: hospitalController),
                  _buildInputPage(
                      title: "Doctor ID",
                      hint: "Enter your doctor id",
                      controller: doctorIdController),
                  _buildInputPage(
                      title: "Caregiver ID",
                      hint: "Enter your caregiver id",
                      controller: caregiverIdController),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
void dispose() {
  nameController.dispose();
  emailController.dispose();
  passwordController.dispose();
  confirmPasswordController.dispose();
  ageController.dispose();
  locationController.dispose();
  hospitalController.dispose();
  doctorIdController.dispose();
  caregiverIdController.dispose();
  otherDiseaseController.dispose();
  phoneController.dispose();
  cityController.dispose();
  _pageController.dispose();
  super.dispose();
}


  // ---------- INPUT PAGE ----------
 // In _buildInputPage, update the TextField and add validator logic
Widget _buildInputPage({
  required String title,
  required String hint,
  required TextEditingController controller,
  bool isPassword = false,
  TextInputType keyboardType = TextInputType.text,
}) {
  String? errorText;

  // Determine error based on field
  if (controller == emailController && controller.text.isNotEmpty) {
    if (!isValidEmail(controller.text)) errorText = "Invalid email";
  } else if (controller == ageController && controller.text.isNotEmpty) {
    if (!isValidAge(controller.text)) errorText = "Age must be 30-120";
  } else if (controller == passwordController) {
    errorText = passwordValidator(controller.text);
    if (errorText == null &&
        confirmPasswordController.text.isNotEmpty &&
        confirmPasswordController.text != passwordController.text) {
      errorText = "Passwords do not match";
    }
  } else if (controller == phoneController && controller.text.isNotEmpty) {
    if (!isValidPhone(controller.text)) errorText = "Invalid phone number";
  }

  return Stack(
    children: [
      SingleChildScrollView(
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
            TextField(
              controller: controller,
              obscureText: isPassword ? _obscurePassword : false,
              keyboardType: keyboardType,
              style: const TextStyle(color: kTextPrimary),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: kTextSecondary),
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
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      )
                    : null,
                filled: true,
                fillColor: kSecondary,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}), // Update errorText on change
            ),
            if (controller == passwordController) ...[
              const SizedBox(height: 14),
              TextField(
                controller: confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                style: const TextStyle(color: kTextPrimary),
                decoration: InputDecoration(
                  hintText: "Confirm your password",
                  hintStyle: const TextStyle(color: kTextSecondary),
                  errorText: confirmPasswordController.text.isEmpty
                      ? "Confirm password is required"
                      : confirmPasswordController.text !=
                              passwordController.text
                          ? "Passwords do not match"
                          : null,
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
                  filled: true,
                  fillColor: kSecondary,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: 40),
            _navigationButtons(forceSubmit: true),
          ],
        ),
      ),
      if (currentPage != 0) _backButton(),
    ],
  );
}


  // ---------- GENDER PAGE ----------
  Widget _buildGenderPage() {
    final genders = ["Male", "Female"];
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("Gender",
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary)),
              const SizedBox(height: 30),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: genders.map((g) {
                  final isSelected = selectedGender == g;
                  return GestureDetector(
                    onTap: () => setState(() => selectedGender = g),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? kTextPrimary : kSecondary,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Text(
                        g,
                        style: TextStyle(
                          color: isSelected ? kPrimary : kTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),
              _navigationButtons(forceSubmit: true),
            ],
          ),
        ),
        _backButton(),
      ],
    );
  }

  // ---------- CHRONIC DISEASE PAGE ----------
  Widget _buildChronicDiseasePage() {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("Chronic Disease",
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary)),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: chronicOptions.map((d) {
                  final isSelected = selectedDiseases.contains(d);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (d == "None") {
                          selectedDiseases = ["None"];
                          otherDiseaseController.clear();
                        } else {
                          selectedDiseases.remove("None");
                          isSelected
                              ? selectedDiseases.remove(d)
                              : selectedDiseases.add(d);
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? kTextPrimary : kSecondary,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Text(
                        d,
                        style: TextStyle(
                            color: isSelected ? kPrimary : kTextPrimary),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (selectedDiseases.contains("Other"))
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: TextField(
                    controller: otherDiseaseController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: "Please specify",
                      filled: true,
                      fillColor: kSecondary,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 40),
              _navigationButtons(forceSubmit: true),
            ],
          ),
        ),
        _backButton(),
      ],
    );
  }

  // ---------- NAV BUTTONS ----------
  Widget _navigationButtons({bool forceSubmit = false}) {
    bool isLastPage = currentPage == 11;

    return Row(
      children: [
        if (currentPage != 0)
          Expanded(
            child: OutlinedButton(
              onPressed: prevPage,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                side: const BorderSide(color: kTextPrimary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                "Back",
                style:
                    TextStyle(color: kTextPrimary, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        if (currentPage != 0) const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: isLoading
    ? null
    : () {
        if (!validateCurrentPage()) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Please complete this field correctly"),
            ),
          );
          return;
        }

        if (isLastPage) {
          submitForm();
        } else {
          nextPage();
        }
      },

            style: ElevatedButton.styleFrom(
              backgroundColor: kAccent,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: isLoading
    ? const CircularProgressIndicator(color: Colors.white)
    : Text(
        isLastPage ? "Submit" : "Next",
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w600),
      ),

          ),
        ),
      ],
    );
  }

  // ---------- BACK BUTTON ----------
  Widget _backButton() {
    return Positioned(
      top: 10,
      left: 10,
      child: Container(
        decoration: BoxDecoration(color: kSecondary, shape: BoxShape.circle),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: kTextPrimary),
          onPressed: prevPage,
        ),
      ),
    );
  }
}
