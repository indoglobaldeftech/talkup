// lib/models/user_model.dart (Enhanced version)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserModel {
  final String uid;
  final String phoneNumber;
  final String? displayName;
  final String? email;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final String? profilePictureUrl;
  final Map<String, dynamic>? preferences;
  final int totalTranslations;
  final int minutesUsed;
  final String status;

  UserModel({
    required this.uid,
    required this.phoneNumber,
    this.displayName,
    this.email,
    required this.createdAt,
    required this.lastLoginAt,
    this.isEmailVerified = false,
    this.isPhoneVerified = true,
    this.profilePictureUrl,
    this.preferences,
    this.totalTranslations = 0,
    this.minutesUsed = 0,
    this.status = 'active',
  });

  /// Create UserModel from Firebase User with error handling
  factory UserModel.fromFirebaseUser(User firebaseUser) {
    try {
      final now = DateTime.now();

      return UserModel(
        uid: firebaseUser.uid,
        phoneNumber: firebaseUser.phoneNumber ?? '',
        displayName: firebaseUser.displayName,
        email: firebaseUser.email,
        createdAt: firebaseUser.metadata.creationTime ?? now,
        lastLoginAt: firebaseUser.metadata.lastSignInTime ?? now,
        isEmailVerified: firebaseUser.emailVerified,
        isPhoneVerified: firebaseUser.phoneNumber != null,
        preferences: {
          'sourceLanguage': 'en',
          'targetLanguage': 'hi',
          'autoTTS': true,
          'notifications': true,
        },
      );
    } catch (e) {
      print('❌ Error creating UserModel from Firebase User: $e');

      // Fallback with minimal data
      return UserModel(
        uid: firebaseUser.uid,
        phoneNumber: firebaseUser.phoneNumber ?? '',
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
    }
  }

  /// Convert to Firestore document with error handling
  Map<String, dynamic> toFirestore() {
    try {
      return {
        'uid': uid,
        'phoneNumber': phoneNumber,
        'displayName': displayName,
        'email': email,
        'createdAt': Timestamp.fromDate(createdAt),
        'lastLoginAt': Timestamp.fromDate(lastLoginAt),
        'isEmailVerified': isEmailVerified,
        'isPhoneVerified': isPhoneVerified,
        'profilePictureUrl': profilePictureUrl,
        'preferences': preferences ?? {
          'sourceLanguage': 'en',
          'targetLanguage': 'hi',
          'autoTTS': true,
          'notifications': true,
        },
        'totalTranslations': totalTranslations,
        'minutesUsed': minutesUsed,
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };
    } catch (e) {
      print('❌ Error converting UserModel to Firestore: $e');

      // Fallback with essential data only
      return {
        'uid': uid,
        'phoneNumber': phoneNumber,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
    }
  }

  /// Create from Firestore document with error handling
  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    try {
      final data = doc.data();
      if (data == null) {
        throw Exception('Document data is null');
      }

      return UserModel(
        uid: data['uid'] ?? doc.id,
        phoneNumber: data['phoneNumber'] ?? '',
        displayName: data['displayName'],
        email: data['email'],
        createdAt: _parseTimestamp(data['createdAt']),
        lastLoginAt: _parseTimestamp(data['lastLoginAt']),
        isEmailVerified: data['isEmailVerified'] ?? false,
        isPhoneVerified: data['isPhoneVerified'] ?? true,
        profilePictureUrl: data['profilePictureUrl'],
        preferences: data['preferences'] != null
            ? Map<String, dynamic>.from(data['preferences'])
            : {
          'sourceLanguage': 'en',
          'targetLanguage': 'hi',
          'autoTTS': true,
          'notifications': true,
        },
        totalTranslations: data['totalTranslations'] ?? 0,
        minutesUsed: data['minutesUsed'] ?? 0,
        status: data['status'] ?? 'active',
      );
    } catch (e) {
      print('❌ Error creating UserModel from Firestore: $e');

      // Fallback with minimal data
      final now = DateTime.now();
      return UserModel(
        uid: doc.id,
        phoneNumber: '',
        createdAt: now,
        lastLoginAt: now,
      );
    }
  }

  /// Helper method to parse Timestamp safely
  static DateTime _parseTimestamp(dynamic timestamp) {
    try {
      if (timestamp is Timestamp) {
        return timestamp.toDate();
      } else if (timestamp is String) {
        return DateTime.parse(timestamp);
      } else {
        return DateTime.now();
      }
    } catch (e) {
      return DateTime.now();
    }
  }

  @override
  String toString() {
    return 'UserModel(uid: $uid, phoneNumber: $phoneNumber, displayName: $displayName)';
  }
}
