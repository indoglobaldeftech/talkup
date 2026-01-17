import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../model/user_model.dart';

class FirestoreService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ///Save user data to Firestore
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
      print('✅ Last login updated successfully');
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
      print('✅ Translation count incremented successfully');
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
      print('✅ Minutes used updated successfully');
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

  /// Save data with auto-generated ID
  Future<String?> saveDataSimple({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    try {
      // Add timestamp
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();

      DocumentReference docRef = await _firestore
          .collection(collection)
          .add(data);

      print('✅ Data saved with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error saving data: $e');
      return null;
    }
  }

  /// Update user minutes after purchase
  Future<bool> addMinutesToUser(String uid, int minutesToAdd) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'totalMinutes': FieldValue.increment(minutesToAdd),
        'remainingMinutes': FieldValue.increment(minutesToAdd),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Added $minutesToAdd minutes to user $uid');
      return true;
    } catch (e) {
      print('❌ Error adding minutes to user: $e');
      return false;
    }
  }

  Future<bool> updateRemainingMinutes(String uid, int minutesUsed) async {
    try {
      final userDocRef = _firestore.collection('users').doc(uid);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userDocRef);
        if (!snapshot.exists) throw Exception("User document not found");

        int currentRemaining = snapshot.get('remainingMinutes') ?? 0;
        int currentUsed = snapshot.get('minutesUsed') ?? 0;

        // Calculate new remaining (capped at zero)
        int newRemaining = (currentRemaining - minutesUsed).clamp(0, currentRemaining);

        // Calculate new used minutes
        int newUsed = currentUsed + minutesUsed;

        // Update fields in transaction
        transaction.update(userDocRef, {
          'remainingMinutes': newRemaining,
          'minutesUsed': newUsed,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

      print('✅ Deducted $minutesUsed minutes from user $uid with clamped remaining');
      return true;
    } catch (e) {
      print('❌ Error updating remaining minutes: $e');
      return false;
    }
  }



  /// Reset user minutes (admin function)
  Future<bool> resetUserMinutes(String uid, int newTotal) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'totalMinutes': newTotal,
        'remainingMinutes': newTotal,
        'minutesUsed': 0,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Reset user $uid minutes to $newTotal');
      return true;
    } catch (e) {
      print('❌ Error resetting user minutes: $e');
      return false;
    }
  }
}
