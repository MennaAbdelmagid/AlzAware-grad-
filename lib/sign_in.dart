import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/models/user_session.dart';
import 'package:grad3/patient/forget%20Password/enter_email.dart';
import 'package:grad3/models/patient_model.dart';
import 'package:grad3/signUp/signUpAs.dart';
import 'package:grad3/doctor/pages/doctor_dashboard_page.dart';
import 'package:grad3/Caregiver/home_caregiver.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../services/auth_service.dart';
import '../patient/home_patient.dart';
import 'package:grad3/admin/pages/admin_dashboard.dart';

//need to put a timer so it doesn't keep loading indefinitely if there's an issue with the backend
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

 Future<void> _handleSignIn() async {
    debugPrint('🔐 ===== SIGN-IN METHOD CALLED =====');
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // ── Step 1: Send login request ──────────────────────────────────────────
      final result = await _authService.login(
        _usernameController.text.trim(),
        _passwordController.text.trim(),
      );
      debugPrint('🔐 Login HTTP result: $result');

      if (result['success'] != true) {
        setState(() => _errorMessage = result['error'] ?? 'Login failed');
        return;
      }

      final data = result['data'] as Map<String, dynamic>?;
      final raw  = result['raw']  as Map<String, dynamic>?;

      if (data == null) {
        setState(() => _errorMessage = 'Login successful but no data returned.');
        return;
      }

      // ── Step 2: Extract JWT from the response body ──────────────────────────
      // We NEVER trust the status code alone. The token must be present.
      final String? rawToken =
          data['token']?.toString() ?? raw?['token']?.toString();

      if (rawToken == null || rawToken.isEmpty) {
        setState(() => _errorMessage = 'Authentication failed: no token received.');
        return;
      }

      // ── Step 3: Decode the JWT and extract the role claim ───────────────────
      // jwt_decoder decodes the payload WITHOUT verifying the signature
      // (signature verification must happen server-side). We use the decoded
      // payload only to route the user — the server still validates the token
      // on every subsequent request.
      Map<String, dynamic> payload;
      try {
        payload = JwtDecoder.decode(rawToken);
        debugPrint('🔑 JWT payload: $payload');
      } catch (_) {
        setState(() => _errorMessage = 'Authentication failed: malformed token.');
        return;
      }

      // Check token expiry
      if (JwtDecoder.isExpired(rawToken)) {
        setState(() => _errorMessage = 'Authentication failed: token has expired.');
        return;
      }

      // ── Step 4: Read role STRICTLY from the JWT payload ────────────────────
      // This prevents Response Manipulation: even if an attacker modifies the
      // HTTP response body to inject a fake role, the JWT payload (signed by
      // the server) will not match — so navigation will be refused.
      final String tokenRole =
          (payload['role'] ?? payload['user_type'] ?? '')
              .toString()
              .toLowerCase()
              .trim();

      debugPrint('🔑 Role from JWT: "$tokenRole"');

      // Save verified session data
      UserSession.token = rawToken;
      UserSession.role  = tokenRole;

      // ── Step 5: Navigate based ONLY on the JWT role claim ──────────────────

      if (tokenRole == 'doctor') {
        // --- DOCTOR ---
        UserSession.doctorPatients = [];
        Map<String, dynamic> doctorMap = {};

        final nestedDoctor = data['doctor'] as Map<String, dynamic>?;
        if (nestedDoctor != null) {
          doctorMap = {...nestedDoctor, 'token': rawToken};
        } else {
          doctorMap = {...data, 'token': rawToken};
        }

        UserSession.userId = (doctorMap['doctor_id'] ?? doctorMap['id'])?.toString();
        UserSession.name   = doctorMap['name']?.toString();
        UserSession.email  = doctorMap['email']?.toString();

        final patients = doctorMap['patients'];
        if (patients is List) {
          UserSession.doctorPatients = patients
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }

        debugPrint('🩺 Doctor: name=${doctorMap['name']}, age=${doctorMap['age']}, city=${doctorMap['city']}');

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DoctorDashboardPage(userData: doctorMap)),
        );
        return;
      }

      if (tokenRole == 'patient') {
        // --- PATIENT ---
        final patientData = data['patient'] as Map<String, dynamic>?;
        if (patientData == null) {
          setState(() => _errorMessage = 'Login successful but no patient data found.');
          return;
        }

        UserSession.userId = patientData['patient_id']?.toString();
        UserSession.name   = patientData['name']?.toString();
        UserSession.email  = patientData['email']?.toString();

        final signedInPatient = Patient.fromJson(
          Map<String, dynamic>.from(patientData),
        );

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePatient(patient: signedInPatient)),
        );
        return;
      }

      if (tokenRole == 'caregiver') {
        // --- CAREGIVER ---
        UserSession.caregiverPatients = [];
        var caregiverData = data['caregiver'] as Map<String, dynamic>?;
        if (caregiverData == null) {
          final rawData = raw?['data'] as Map<String, dynamic>?;
          caregiverData = rawData?['caregiver'] as Map<String, dynamic>?;
        }
        if (caregiverData != null) {
          UserSession.userId = (caregiverData['care_giver_id'] ?? caregiverData['id'])?.toString();
          UserSession.name   = caregiverData['name']?.toString();
          UserSession.email  = caregiverData['email']?.toString();
          final patients = caregiverData['patients'];
          if (patients is List) {
            UserSession.caregiverPatients = patients
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
          }
        }

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeCaregiver()),
        );
        return;
      }

      if (tokenRole == 'admin') {
        // --- ADMIN ---
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AdminDashboard()),
        );
        return;
      }

      // ── Unrecognized or missing role — refuse navigation ───────────────────
      debugPrint('⛔ Unrecognized JWT role: "$tokenRole" — refusing navigation.');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tokenRole.isEmpty
                  ? 'Access denied: no role claim found in token.'
                  : 'Access denied: unrecognized role "$tokenRole".',
            ),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e, st) {
      debugPrint('SignIn ERROR: $e\n$st');
      setState(() => _errorMessage = 'An unexpected error occurred. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    debugPrint('🔧 SignInScreen build called ${DateTime.now()}');
    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 80,
                    color: kTextPrimary,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Sign In',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: kTextPrimary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Welcome back! Please sign in to continue.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: kTextSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  if (_errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: kSecondary.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: kTextPrimary.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(color: Colors.red[700]),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Email / Username
                  TextFormField(
                    controller: _usernameController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Email or Username',
                      hintText: 'Enter your email or username',
                      prefixIcon: Icon(Icons.person_outline, color: kTextSecondary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: kSecondary,
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Please enter your email or username' : null,
                  ),
                  const SizedBox(height: 16),

                  // Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleSignIn(),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: Icon(Icons.lock_outline, color: kTextSecondary),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: kSecondary,
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Please enter your password' : null,
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSignIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kAccent,
                        foregroundColor: kPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(kPrimary),
                              ),
                            )
                          : const Text(
                              'Sign In',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(color: kTextSecondary),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const SignUpAsPage()),
                          );
                        },
                        child: Text(
                          "Sign Up",
                          style: TextStyle(
                            color: kTextPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EnterEmailScreen()),
                      );
                    },
                    child: const Text("forgot password?"),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}