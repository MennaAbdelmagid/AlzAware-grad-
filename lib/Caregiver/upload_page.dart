import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_session.dart';
import '../services/s3_service.dart';
import '../services/training_service.dart';
import 'dart:io';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  // AWS S3 credentials — set via env / local config; never commit real keys
  final S3Service _s3Service = S3Service(
    accessKeyId: const String.fromEnvironment(
      'AWS_ACCESS_KEY_ID',
      defaultValue: 'YOUR_AWS_ACCESS_KEY_ID',
    ),
    secretAccessKey: const String.fromEnvironment(
      'AWS_SECRET_ACCESS_KEY',
      defaultValue: 'YOUR_AWS_SECRET_ACCESS_KEY',
    ),
    bucketName: "mobile-app2",
    region: "eu-north-1",
  );

  final TrainingService _trainingService = TrainingService();

  // --- Session-derived values ---
  /// JWT token for the currently-logged-in caregiver (read from UserSession).
  String? _caregiverToken;

  /// Patient ID linked to this caregiver, used to scope S3 uploads.
  String? _patientId;

  final List<File> _photos = [];
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;
  bool _isTraining = false;
  String _statusMessage = '';
  final TextEditingController _labelController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Read session data once when the page is created.
    _caregiverToken = UserSession.token;
    // Use the first linked patient, if any.
    if (UserSession.caregiverPatients.isNotEmpty) {
      final p = UserSession.caregiverPatients.first;
      // The backend may return `patient_id` or `_id` — handle both.
      _patientId = (p['patient_id'] ?? p['_id'] ?? p['id'])?.toString();
    }
    if (_caregiverToken == null || _caregiverToken!.isEmpty) {
      debugPrint('⚠️ UploadPage: No caregiver token found in UserSession.');
    }
    if (_patientId == null) {
      debugPrint('⚠️ UploadPage: No patient ID found in UserSession.caregiverPatients.');
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();

      if (images.isEmpty) return;

      setState(() {
        for (var image in images) {
          _photos.add(File(image.path));
        }
      });
    } catch (e) {
      _showSnackBar('Error picking images: $e', isError: true);
    }
  }

  Future<void> _pickImagesFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);

      if (image == null) return;

      setState(() {
        _photos.add(File(image.path));
      });
    } catch (e) {
      _showSnackBar('Error taking photo: $e', isError: true);
    }
  }

  Future<void> _uploadAllPhotos() async {
    // Validate label
    if (_labelController.text.trim().isEmpty) {
      _showSnackBar(
        'Please enter a label for the person',
        isError: true,
      );
      return;
    }

    if (_photos.isEmpty) {
      _showSnackBar(
        'Please select photos to upload',
        isError: true,
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _statusMessage = 'Starting upload...';
    });

    int successCount = 0;
    int failCount = 0;
    final label = _labelController.text.trim();

    for (int i = 0; i < _photos.length; i++) {
      final photo = _photos[i];
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = '$timestamp-${i + 1}.jpg';
      // Scope the S3 key to the specific patient so photos are correctly linked
      // in the backend. Falls back to 'unknown_patient' if no ID is resolved.
      final patientFolder = _patientId ?? 'unknown_patient';
      final s3Key = 'training_data/$patientFolder/$label/$filename';

      setState(() {
        _statusMessage = 'Uploading ${i + 1}/${_photos.length}: $label';
      });

      final success = await _s3Service.uploadFile(
        file: photo,
        key: s3Key,
        metadata: {
          'label': label,
          'person': label,
          'patient_id': patientFolder,
        },
      );

      if (success) {
        successCount++;
      } else {
        failCount++;
      }
    }

    setState(() {
      _isUploading = false;
      _statusMessage =
          'Upload complete! Success: $successCount, Failed: $failCount';
    });

    if (failCount == 0) {
      _showSnackBar(
        'All $successCount photos uploaded successfully for $label!',
      );
      setState(() {
        _photos.clear();
        _labelController.clear();
      });
    } else {
      _showSnackBar(
        'Upload completed with $failCount errors',
        isError: true,
      );
    }
  }

  // --- TRIGGER TRAINING (uses caregiver JWT token) ---
  Future<void> _triggerTraining() async {
    // Guard: ensure we have a valid session token before attempting the call.
    if (_caregiverToken == null || _caregiverToken!.isEmpty) {
      _showSnackBar(
        '❌ Session expired. Please log out and log in again.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isTraining = true;
      _statusMessage = 'Sending training request to server...';
    });

    // Pass the caregiver token explicitly to the service.
    final response = await _trainingService.triggerModelTraining(
      token: _caregiverToken,
    );
    final message = response['message'] as String;
    final success = response['success'] as bool;

    setState(() {
      _isTraining = false;
      _statusMessage = message;
    });

    _showSnackBar(message, isError: !success);
  }
  // --- END TRIGGER TRAINING ---

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
    });
  }

  void _clearAll() {
    setState(() {
      _photos.clear();
      _labelController.clear();
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : null,
      ),
    );
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Person Photos'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Header with label input and action buttons
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                // Label input
                TextField(
                  controller: _labelController,
                  decoration: const InputDecoration(
                    labelText: 'Person Label',
                    hintText: 'e.g., john, person1, employee',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  enabled: !_isUploading && !_isTraining,
                ),
                const SizedBox(height: 12),

                // Action buttons row
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isUploading || _isTraining
                              ? null
                              : _pickImages,
                          icon: const Icon(Icons.photo_library),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _photos.isEmpty ? 'Pick Photos' : 'Add More',
                              maxLines: 1,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            backgroundColor: const Color(0xFF1E88E5),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isUploading || _isTraining
                              ? null
                              : _pickImagesFromCamera,
                          icon: const Icon(Icons.camera_alt),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Camera', maxLines: 1),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            backgroundColor: const Color(0xFF42A5F5),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Upload button
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isUploading || _isTraining || _photos.isEmpty
                            ? null
                            : _uploadAllPhotos,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53935),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isUploading
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text('Uploading...'),
                                ],
                              )
                            : Text('Upload ${_photos.length} Photos to S3'),
                      ),
                    ),
                    if (_photos.isNotEmpty && !_isUploading && !_isTraining)
                      IconButton(
                        onPressed: _clearAll,
                        icon: const Icon(Icons.clear_all, color: Colors.red),
                        tooltip: 'Clear all',
                      ),
                  ],
                ),

                const SizedBox(height: 8),

                // --- TRAIN MODEL BUTTON ---
                ElevatedButton.icon(
                  onPressed: _isUploading || _isTraining
                      ? null
                      : _triggerTraining,
                  icon: _isTraining
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.model_training),
                  label: Text(
                    _isTraining ? 'Training...' : 'Train Model on Server',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                // --- END TRAIN MODEL BUTTON ---

                if (_statusMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _statusMessage,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _isTraining || !_isUploading
                            ? const Color(0xFF0D47A1)
                            : Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),

          // Photos count and list
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Chip(
                  label: Text('${_photos.length} photos selected'),
                  avatar: const Icon(Icons.image, size: 20),
                ),
                if (_labelController.text.isNotEmpty)
                  Chip(
                    label: Text('Label: ${_labelController.text}'),
                    backgroundColor: const Color(0xFFE0E0E0),
                  ),
              ],
            ),
          ),

          // Photos grid
          Expanded(
            child: _photos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_upload,
                          size: 100,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select photos for training',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '1. Enter person label\n2. Pick photos from gallery\n3. Upload all photos\n4. Train model',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _photos.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _photos[index],
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: _isUploading || _isTraining
                                  ? null
                                  : () => _removePhoto(index),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              color: Colors.black.withOpacity(0.5),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
