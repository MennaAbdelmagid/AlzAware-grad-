class MriDiagnosisModel {
  final String status;
  final String diagnosis;
  final double confidence;

  MriDiagnosisModel({
    required this.status,
    required this.diagnosis,
    required this.confidence,
  });

  // Maps incoming raw JSON back into explicit safe variables
  factory MriDiagnosisModel.fromJson(Map<String, dynamic> json) {
    return MriDiagnosisModel(
      status: json['status'] ?? 'Error',
      diagnosis: json['diagnosis'] ?? 'No evaluation text available',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
    );
  }
}