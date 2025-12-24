import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

/// Service for Firebase Storage operations
class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Storage paths
  static const String _profilePhotosPath = 'profile_photos';
  static const String _agentDocumentsPath = 'agent_documents';
  static const String _chatImagesPath = 'chat_images';

  // ==================== PROFILE PHOTOS ====================

  /// Uploads profile photo
  Future<String> uploadProfilePhoto(String userId, File file) async {
    final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('$_profilePhotosPath/$fileName');

    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await ref.getDownloadURL();
  }

  /// Deletes profile photo
  Future<void> deleteProfilePhoto(String photoUrl) async {
    try {
      final ref = _storage.refFromURL(photoUrl);
      await ref.delete();
    } catch (e) {
      print('Error deleting profile photo: $e');
    }
  }

  // ==================== AGENT DOCUMENTS ====================

  /// Uploads agent selfie
  Future<String> uploadAgentSelfie(String agentId, File file) async {
    final fileName = '${agentId}_selfie_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('$_agentDocumentsPath/selfies/$fileName');

    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await ref.getDownloadURL();
  }

  /// Uploads NIN document
  Future<String> uploadNinDocument(String agentId, File file) async {
    final fileName = '${agentId}_nin_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('$_agentDocumentsPath/nin/$fileName');

    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await ref.getDownloadURL();
  }

  /// Uploads bank document
  Future<String> uploadBankDocument(String agentId, File file) async {
    final fileName = '${agentId}_bank_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('$_agentDocumentsPath/bank/$fileName');

    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await ref.getDownloadURL();
  }

  /// Deletes agent document
  Future<void> deleteAgentDocument(String documentUrl) async {
    try {
      final ref = _storage.refFromURL(documentUrl);
      await ref.delete();
    } catch (e) {
      print('Error deleting agent document: $e');
    }
  }

  // ==================== CHAT IMAGES ====================

  /// Uploads chat image
  Future<String> uploadChatImage(String chatId, File file) async {
    final fileName = '${chatId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('$_chatImagesPath/$fileName');

    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await ref.getDownloadURL();
  }

  /// Deletes chat image
  Future<void> deleteChatImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      print('Error deleting chat image: $e');
    }
  }

  // ==================== GENERIC OPERATIONS ====================

  /// Uploads file to custom path
  Future<String> uploadFile({
    required String path,
    required File file,
    String contentType = 'application/octet-stream',
    Map<String, String>? metadata,
  }) async {
    final ref = _storage.ref().child(path);

    final settableMetadata = SettableMetadata(
      contentType: contentType,
      customMetadata: metadata,
    );

    await ref.putFile(file, settableMetadata);
    return await ref.getDownloadURL();
  }

  /// Uploads file with progress tracking
  Stream<TaskSnapshot> uploadFileWithProgress({
    required String path,
    required File file,
    String contentType = 'application/octet-stream',
  }) {
    final ref = _storage.ref().child(path);
    final task = ref.putFile(
      file,
      SettableMetadata(contentType: contentType),
    );

    return task.snapshotEvents;
  }

  /// Gets download URL
  Future<String> getDownloadUrl(String path) async {
    final ref = _storage.ref().child(path);
    return await ref.getDownloadURL();
  }

  /// Deletes file
  Future<void> deleteFile(String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
    } catch (e) {
      print('Error deleting file: $e');
    }
  }

  /// Deletes file by URL
  Future<void> deleteFileByUrl(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      print('Error deleting file by URL: $e');
    }
  }

  /// Lists files in directory
  Future<List<String>> listFiles(String path) async {
    final ref = _storage.ref().child(path);
    final result = await ref.listAll();

    final urls = <String>[];
    for (final item in result.items) {
      final url = await item.getDownloadURL();
      urls.add(url);
    }

    return urls;
  }

  /// Gets file metadata
  Future<FullMetadata> getMetadata(String path) async {
    final ref = _storage.ref().child(path);
    return await ref.getMetadata();
  }

  /// Updates file metadata
  Future<void> updateMetadata(
    String path,
    Map<String, String> customMetadata,
  ) async {
    final ref = _storage.ref().child(path);
    await ref.updateMetadata(
      SettableMetadata(customMetadata: customMetadata),
    );
  }

  // ==================== UTILITY METHODS ====================

  /// Gets upload progress percentage
  double getUploadProgress(TaskSnapshot snapshot) {
    return snapshot.bytesTransferred / snapshot.totalBytes;
  }

  /// Checks if upload is complete
  bool isUploadComplete(TaskSnapshot snapshot) {
    return snapshot.state == TaskState.success;
  }

  /// Cancels upload task
  Future<void> cancelUpload(UploadTask task) async {
    await task.cancel();
  }

  /// Pauses upload task
  Future<void> pauseUpload(UploadTask task) async {
    await task.pause();
  }

  /// Resumes upload task
  Future<void> resumeUpload(UploadTask task) async {
    await task.resume();
  }
}
