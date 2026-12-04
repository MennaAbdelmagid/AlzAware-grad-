import 'package:flutter/material.dart';
import 'app_theme.dart';
import '../services/admin_service.dart';

class UserFormPage extends StatefulWidget {
  final String role;
  UserFormPage({required this.role});

  @override
  _UserFormPageState createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  bool _isSubmitting = false;

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isSubmitting = true);
      bool success = await AdminService().addUser(widget.role, _formData);
      setState(() => _isSubmitting = false);
      if (success) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 10),
                Text("Failed to add user"),
              ],
            ),
            backgroundColor: AppColors.cardRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Add ${widget.role[0].toUpperCase()}${widget.role.substring(1)}",
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_getRoleIcon(), size: 28, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "New ${widget.role}",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 13,
                      ),
                    ),
                    const Text(
                      "Fill in the details below",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Form
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle("Basic Information"),
                    const SizedBox(height: 12),
                    _buildField("Full Name", "name", Icons.person_rounded),
                    _buildField("Email", "email", Icons.email_rounded),
                    _buildField(
                      "Password",
                      "password",
                      Icons.lock_rounded,
                      obscure: true,
                    ),
                    _buildGenderDropdown(),

                    if (widget.role == 'doctor') ...[
                      const SizedBox(height: 20),
                      _sectionTitle("Professional Info"),
                      const SizedBox(height: 12),
                      _buildField(
                        "Specialization",
                        "specialization",
                        Icons.star_rounded,
                      ),
                      _buildField(
                        "Age",
                        "age",
                        Icons.cake_rounded,
                        isNumber: true,
                      ),
                      _buildField("Phone", "phone", Icons.phone_rounded),
                      _buildField("City", "city", Icons.location_city_rounded),
                      _buildField(
                        "Clinic Address",
                        "clinic_address",
                        Icons.business_rounded,
                      ),
                    ],

                    if (widget.role == 'caregiver') ...[
                      const SizedBox(height: 20),
                      _sectionTitle("Caregiver Info"),
                      const SizedBox(height: 12),
                      _buildField(
                        "Relation",
                        "relation",
                        Icons.family_restroom_rounded,
                      ),
                      _buildField("Phone", "phone", Icons.phone_rounded),
                      _buildField("City", "city", Icons.location_city_rounded),
                      _buildField("Address", "address", Icons.place_rounded),
                      _buildField(
                        "Confirm Password",
                        "confirm_password",
                        Icons.lock_rounded,
                        obscure: true,
                      ),
                    ],

                    if (widget.role == 'patient') ...[
                      const SizedBox(height: 20),
                      _sectionTitle("Patient Info"),
                      const SizedBox(height: 12),
                      _buildField(
                        "Age",
                        "age",
                        Icons.cake_rounded,
                        isNumber: true,
                      ),
                      _buildField("Phone", "phone", Icons.phone_rounded),
                      _buildField("City", "city", Icons.location_city_rounded),
                      _buildField("Address", "address", Icons.place_rounded),
                      _buildField(
                        "Hospital Address",
                        "hospital_address",
                        Icons.local_hospital_rounded,
                      ),
                      _buildField(
                        "Chronic Disease",
                        "chronic_disease",
                        Icons.medical_information_rounded,
                      ),
                      _buildField(
                        "Doctor ID",
                        "doctor_id",
                        Icons.badge_rounded,
                      ),
                      _buildField(
                        "Caregiver ID",
                        "care_giver_id",
                        Icons.badge_rounded,
                      ),
                    ],

                    const SizedBox(height: 28),
                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: _isSubmitting
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.accent,
                                strokeWidth: 3,
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                gradient: AppColors.accentGradient,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.accent.withOpacity(0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: _submit,
                                icon: const Icon(
                                  Icons.person_add_rounded,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  "Create User",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getRoleIcon() {
    switch (widget.role) {
      case 'doctor':
        return Icons.medical_services_rounded;
      case 'caregiver':
        return Icons.family_restroom_rounded;
      case 'patient':
        return Icons.person_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildField(
    String label,
    String key,
    IconData icon, {
    bool obscure = false,
    bool isNumber = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.accent, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        obscureText: obscure,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        validator: (value) => value == null || value.trim().isEmpty
            ? 'This field is required'
            : null,
        onSaved: (value) {
          String cleanValue = value?.trim() ?? "";
          _formData[key] = isNumber ? int.tryParse(cleanValue) : cleanValue;
        },
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: "Gender",
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.wc_rounded,
              color: AppColors.accent,
              size: 20,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        items: const [
          DropdownMenuItem(value: "male", child: Text("Male")),
          DropdownMenuItem(value: "female", child: Text("Female")),
        ],
        onChanged: (value) {},
        onSaved: (value) => _formData['gender'] = value,
        validator: (value) => value == null ? 'Please select a gender' : null,
      ),
    );
  }
}
