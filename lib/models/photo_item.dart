import 'dart:io';

class PhotoItem {
  File? file;
  String label;
  String key; // S3 key

  PhotoItem({
    this.file,
    required this.label,
    required this.key,
  });

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'key': key,
    };
  }
}

