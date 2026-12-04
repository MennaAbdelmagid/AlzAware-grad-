/// Helper to extract patient data regardless of key naming convention.
/// The API may use snake_case, camelCase, or different key names entirely.
class PatientHelper {
  final Map<String, dynamic> _raw;

  PatientHelper(this._raw);

  /// Try multiple possible keys and return the first non-null value
  dynamic _get(List<String> keys, [dynamic fallback]) {
    for (final key in keys) {
      if (_raw.containsKey(key) && _raw[key] != null) {
        return _raw[key];
      }
    }
    return fallback;
  }

  String get id => _get(['id', '_id', 'user_id', 'patient_id', 'uuid'], '')?.toString() ?? '';
  
  String get name => _get([
    'name', 'full_name', 'fullName', 'patient_name', 'patientName',
    'first_name', 'firstName', 'username',
  ], 'Unknown')?.toString() ?? 'Unknown';

  String get age => _get(['age', 'patient_age'], '-')?.toString() ?? '-';
  
  String get gender => _get(['gender', 'sex'], '-')?.toString() ?? '-';
  
  String get city => _get(['city', 'address', 'location'], '-')?.toString() ?? '-';
  
  String get phone => _get(['phone', 'phone_number', 'phoneNumber', 'mobile'], '-')?.toString() ?? '-';

  String get email => _get(['email', 'e_mail'], '-')?.toString() ?? '-';

  String get alzheimerLevel => _get([
    'alzhiemer_level', 'alzheimer_level', 'alzhiemerLevel', 'alzheimerLevel',
    'disease_level', 'level',
  ], '-')?.toString() ?? '-';

  List<dynamic> get conditions {
    final val = _get(['conditions', 'medical_conditions', 'medicalConditions', 'diseases']);
    if (val is List) return val;
    if (val is String && val.isNotEmpty) return [val];
    // لو فيه alzheimer level نعرضه كـ condition
    final level = alzheimerLevel;
    if (level != '-' && level.isNotEmpty) return [level.replaceAll('_', ' ')];
    return [];
  }

  List<dynamic> get medications {
    final val = _get(['medications', 'prescriptions', 'medicines', 'drugs']);
    if (val is List) return val;
    return [];
  }

  /// Returns the raw map with normalized keys added (for passing to child widgets)
  Map<String, dynamic> get normalized {
    return {
      ..._raw,
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'city': city,
      'phone': phone,
      'email': email,
      'conditions': conditions,
      'medications': medications,
      'alzhiemer_level': alzheimerLevel,
    };
  }
}
