import 'dart:io';
import 'package:flutter/material.dart';
import 'package:grad3/services/doctor_service.dart';
import 'package:image_picker/image_picker.dart';

class MriUploadScreen extends StatefulWidget {
  const MriUploadScreen({Key? key}) : super(key: key);

  @override
  State<MriUploadScreen> createState() => _MriUploadScreenState();
}

class _MriUploadScreenState extends State<MriUploadScreen> {
  File? _selectedImage;
  bool _isLoading = false;
  String _errorMessage = "";
  String _diagnosisResult = "";
  double _confidenceScore = 0.0;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 100, // Vital for preserving MRI fidelity 
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _diagnosisResult = ""; 
          _errorMessage = "";
        });
        
        _processMriScan(_selectedImage!);
      }
    } catch (e) {
      setState(() => _errorMessage = "Failed to select image.");
    }
  }

  Future<void> _processMriScan(File imageFile) async {
    setState(() => _isLoading = true);

    try {
  // 1. Call the updated static method directly
  final Map<String, dynamic>? responseData = await DoctorService.uploadMriScan(imageFile);
  
  setState(() {
    if (responseData != null) {
      // 2. Map the raw JSON fields right into your UI display logic
      // Modify keys ('diagnosis', 'confidence') based on your exact backend keys
      _diagnosisResult = responseData['diagnosis'] ?? 'No text generated';
      _confidenceScore = (responseData['confidence'] ?? 0.0).toDouble();
    }
    _isLoading = false;
  });
} catch (error) {
      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Alzheimer's Scan Diagnosis")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: _selectedImage != null
                  ? Image.file(_selectedImage!, fit: BoxFit.contain)
                  : Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, size: 50)),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text("Gallery"),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera),
                  label: const Text("Camera"),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_isLoading) const CircularProgressIndicator(),
            if (_diagnosisResult != "")
              Card(
                color: Colors.green[50],
                child: ListTile(
                  title: Text("Result: ${_diagnosisResult}"),
                  subtitle: Text("Confidence: ${(_confidenceScore * 100).toStringAsFixed(1)}%"),
                ),
              ),
            if (_errorMessage.isNotEmpty)
              Text(_errorMessage, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}