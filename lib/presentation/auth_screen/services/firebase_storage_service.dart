import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;

class FirebaseStorageService extends GetxService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload profile image to Firebase Storage
  Future<String?> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      print('📤 Starting image upload for user: $userId');
      
      // Generate unique filename with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(imageFile.path);
      final fileName = 'profile_${userId}_$timestamp$extension';
      
      // Create storage reference
      final storageRef = _storage
          .ref()
          .child('profile_images')
          .child(fileName);
      
      print('📁 Upload path: profile_images/$fileName');
      
      // Upload file with metadata
      final uploadTask = storageRef.putFile(
        imageFile,
        SettableMetadata(
          contentType: _getContentType(extension),
          customMetadata: {
            'userId': userId,
            'uploadTime': timestamp.toString(),
            'type': 'profile_image',
          },
        ),
      );
      
      // Monitor upload progress (optional)
      uploadTask.snapshotEvents.listen((taskSnapshot) {
        final progress = (taskSnapshot.bytesTransferred / taskSnapshot.totalBytes) * 100;
        print('📊 Upload progress: ${progress.toStringAsFixed(1)}%');
      });
      
      // Wait for completion
      final snapshot = await uploadTask;
      
      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      print('✅ Image uploaded successfully');
      print('🔗 Download URL: $downloadUrl');
      
      return downloadUrl;
      
    } on FirebaseException catch (e) {
      print('❌ Firebase Storage error: ${e.code} - ${e.message}');
      throw Exception('Upload failed: ${e.message}');
    } catch (e) {
      print('❌ Unexpected error during upload: $e');
      throw Exception('Upload failed: ${e.toString()}');
    }
  }

  /// Delete profile image from Firebase Storage
  Future<bool> deleteProfileImage(String imageUrl) async {
    try {
      print('🗑️ Deleting image: $imageUrl');
      
      // Extract storage reference from URL
      final ref = _storage.refFromURL(imageUrl);
      
      // Delete the file
      await ref.delete();
      
      print('✅ Image deleted successfully');
      return true;
      
    } on FirebaseException catch (e) {
      print('❌ Firebase Storage delete error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('❌ Unexpected error during deletion: $e');
      return false;
    }
  }

  /// Get content type based on file extension
  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  /// Compress and optimize image before upload (optional enhancement)
  Future<File?> compressImage(File imageFile) async {
    try {
      // This is a placeholder for image compression
      // You can implement image compression using packages like:
      // - flutter_image_compress
      // - image (dart package)
      
      print('🗜️ Image compression not implemented yet');
      return imageFile;
      
    } catch (e) {
      print('❌ Error compressing image: $e');
      return imageFile;
    }
  }

  /// Get storage usage statistics (optional)
  Future<Map<String, dynamic>> getStorageStats(String userId) async {
    try {
      final listResult = await _storage
          .ref()
          .child('profile_images')
          .listAll();

      var totalSize = 0;
      var userFiles = 0;

      for (final item in listResult.items) {
        final metadata = await item.getMetadata();
        if (metadata.customMetadata?['userId'] == userId) {
          totalSize += metadata.size ?? 0;
          userFiles++;
        }
      }

      return {
        'totalFiles': userFiles,
        'totalSize': totalSize,
        'totalSizeMB': (totalSize / 1024 / 1024).toStringAsFixed(2),
      };
      
    } catch (e) {
      print('❌ Error getting storage stats: $e');
      return {'totalFiles': 0, 'totalSize': 0, 'totalSizeMB': '0.00'};
    }
  }
}