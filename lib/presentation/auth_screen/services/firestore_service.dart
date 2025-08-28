import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../model/user_model.dart';

class FirestoreService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  /// Save user data to Firestore
  Future<bool> saveUserData(UserModel user) async {
    try {
      print('💾 Saving user data to Firestore...');
      print('   UID: ${user.uid}');
      print('   Phone: ${user.phoneNumber}');
      await _firestore.collection('users').doc(user.uid).set(user.toFirestore(), SetOptions(merge: true));
      print('✅ User data saved successfully to Firestore');
      return true;
    } catch (e) {
      print('❌ Error saving user data to Firestore: $e');
      return false;
    }
  }
  /// Get user data from Firestore
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('❌ Error getting user data from Firestore: $e');
      return null;
    }
  }

  /// Update user data
  Future<bool> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('users').doc(uid).update(data);

      print('✅ User data updated successfully');
      return true;
    } catch (e) {
      print('❌ Error updating user data: $e');
      return false;
    }
  }

  /// Update last login time
  Future<void> updateLastLogin(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error updating last login: $e');
    }
  }

  /// Increment translation count
  Future<void> incrementTranslationCount(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'totalTranslations': FieldValue.increment(1),
      });
    } catch (e) {
      print('❌ Error incrementing translation count: $e');
    }
  }

  /// Update minutes used
  Future<void> updateMinutesUsed(String uid, int minutes) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'minutesUsed': FieldValue.increment(minutes),
      });
    } catch (e) {
      print('❌ Error updating minutes used: $e');
    }
  }

  /// Check if user document exists
  Future<bool> userExists(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Delete user data (for account deletion)
  Future<bool> deleteUserData(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).delete();
      print('✅ User data deleted successfully');
      return true;
    } catch (e) {
      print('❌ Error deleting user data: $e');
      return false;
    }
  }

  /// Get all users (admin function)
  Stream<QuerySnapshot<Map<String, dynamic>>> getUsersStream() {
    return _firestore.collection('users').orderBy('createdAt', descending: true).snapshots();
  }

  /// Search users by phone number
  Future<List<UserModel>> searchUsersByPhone(String phoneNumber) async {
    try {
      final querySnapshot = await _firestore.collection('users').where('phoneNumber', isEqualTo: phoneNumber).get();

      return querySnapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    } catch (e) {
      print('❌ Error searching users: $e');
      return [];
    }
  }
}
