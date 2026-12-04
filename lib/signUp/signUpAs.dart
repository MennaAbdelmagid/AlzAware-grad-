import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/signUp/signUpC.dart';
import 'package:grad3/signUp/signUpD.dart';
import 'package:grad3/signUp/signUpP.dart';
import 'package:grad3/sign_in.dart';

class SignUpAsPage extends StatelessWidget {
  const SignUpAsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                // Title
                const Text(
                  "Sign Up As",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: kTextPrimary,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Choose your role to continue",
                  style: TextStyle(
                    fontSize: 16,
                    color: kTextSecondary.withOpacity(0.85),
                  ),
                ),

                const SizedBox(height: 30),

                // Square buttons stacked vertically
                _buildSquareRoleButton(
                  context,
                  title: "Patient",
                  icon: Icons.person_outline,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SignUpP()),
                    );
                  },
                ),

                const SizedBox(height: 20),

                _buildSquareRoleButton(
                  context,
                  title: "Doctor",
                  icon: Icons.medical_services_outlined,
                  onTap: () {
                    Navigator.push(context, 
                    MaterialPageRoute(builder: (context) => SignUpD()),
                    );
                  },
                ),

                const SizedBox(height: 20),

                _buildSquareRoleButton(
                  context,
                  title: "Caregiver",
                  icon: Icons.volunteer_activism_outlined,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => SignUpC()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: TextStyle(
                          color: kTextSecondary.withOpacity(0.75)),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SignInScreen()),
                        );
                      },
                      child: const Text(
                        "Sign In",
                        style: TextStyle(
                          color: kTextSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSquareRoleButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    const double squareSize = 180; // fixed square size (overflow-safe)

    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: squareSize,
          height: squareSize,
          decoration: BoxDecoration(
            color: kTextPrimary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                offset: const Offset(0, 4),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 52,
                color: Colors.white,
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

