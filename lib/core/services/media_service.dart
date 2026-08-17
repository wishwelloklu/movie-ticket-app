import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80, // optimize size
      );

      if (image != null) {
        return image.path;
      }
      return null;
    } catch (e) {
      // Handle permission errors or other exceptions
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  Future<String?> pickImageFromGallery() async {
    return pickImage(ImageSource.gallery);
  }

  Future<String?> pickImageFromCamera() async {
    return pickImage(ImageSource.camera);
  }
}

// Global instance for simplicity, or use Riverpod provider
final mediaService = MediaService();
