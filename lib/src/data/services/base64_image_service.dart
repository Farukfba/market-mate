import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Free alternative to Firebase Storage - stores images as base64 in Realtime Database
/// This avoids the need for Firebase Storage (which requires Blaze plan)
class Base64ImageService {
  
  // ==================== IMAGE COMPRESSION ====================
  
  /// Compresses and converts image to base64
  /// Reduces size to stay within Realtime Database limits (max 256KB per node recommended)
  Future<String> compressAndEncodeImage(File imageFile, {
    int maxWidth = 800,
    int maxHeight = 800,
    int quality = 85,
  }) async {
    try {
      // Read image file
      final bytes = await imageFile.readAsBytes();
      
      // Decode image
      img.Image? image = img.decodeImage(bytes);
      if (image == null) throw Exception('Failed to decode image');
      
      // Resize if larger than max dimensions
      if (image.width > maxWidth || image.height > maxHeight) {
        image = img.copyResize(
          image,
          width: image.width > image.height ? maxWidth : null,
          height: image.height >= image.width ? maxHeight : null,
        );
      }
      
      // Encode to JPEG with quality compression
      final compressedBytes = img.encodeJpg(image, quality: quality);
      
      // Convert to base64
      final base64String = base64Encode(compressedBytes);
      
      // Check size (warn if > 200KB)
      final sizeKB = base64String.length / 1024;
      if (sizeKB > 200) {
        debugPrint('Warning: Compressed image is ${sizeKB.toStringAsFixed(1)}KB');
      }
      
      return base64String;
    } catch (e) {
      throw Exception('Failed to compress image: $e');
    }
  }
  
  /// Compresses image for profile photos (smaller, round)
  Future<String> compressProfilePhoto(File imageFile) async {
    return compressAndEncodeImage(
      imageFile,
      maxWidth: 400,
      maxHeight: 400,
      quality: 80,
    );
  }
  
  /// Compresses image for chat messages
  Future<String> compressChatImage(File imageFile) async {
    return compressAndEncodeImage(
      imageFile,
      maxWidth: 1024,
      maxHeight: 1024,
      quality: 75,
    );
  }
  
  /// Compresses image for agent documents
  Future<String> compressDocumentImage(File imageFile) async {
    return compressAndEncodeImage(
      imageFile,
      maxWidth: 1200,
      maxHeight: 1200,
      quality: 85,
    );
  }
  
  // ==================== HELPER METHODS ====================
  
  /// Gets estimated size in KB of base64 string
  double getBase64SizeKB(String base64String) {
    return base64String.length / 1024;
  }
  
  /// Validates image file
  Future<bool> isValidImageFile(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      return image != null;
    } catch (e) {
      return false;
    }
  }
  
  /// Gets image dimensions
  Future<Map<String, int>?> getImageDimensions(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;
      
      return {
        'width': image.width,
        'height': image.height,
      };
    } catch (e) {
      return null;
    }
  }
}
