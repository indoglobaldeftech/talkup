// lib/models/user_model.dart (Enhanced with totalMinutes and remainingMinutes)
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
  final int totalMinutes;        // NEW: Total minutes purchased/allocated
  final int remainingMinutes;    // NEW: Remaining minutes available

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
    this.totalMinutes = 300,          // Default 5 minutes for new users
    this.remainingMinutes = 300,      // Default 5 minutes remaining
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
        totalMinutes: 300,        // Give new users 5 free minutes
        remainingMinutes: 300,    // 5 minutes remaining initially
      );
    } catch (e) {
      print('❌ Error creating UserModel from Firebase User: $e');

      // Fallback with minimal data
      return UserModel(
        uid: firebaseUser.uid,
        phoneNumber: firebaseUser.phoneNumber ?? '',
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
        totalMinutes: 300,        // Default even in error case
        remainingMinutes: 300,    // Default even in error case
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
        'totalMinutes': totalMinutes,        // Add to Firestore
        'remainingMinutes': remainingMinutes, // Add to Firestore
        'updatedAt': FieldValue.serverTimestamp(),
      };
    } catch (e) {
      print('❌ Error converting UserModel to Firestore: $e');

      // Fallback with essential data only
      return {
        'uid': uid,
        'phoneNumber': phoneNumber,
        'totalMinutes': totalMinutes,        // Include in fallback
        'remainingMinutes': remainingMinutes, // Include in fallback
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
        totalMinutes: data['totalMinutes'] ?? 300,          // Read from Firestore
        remainingMinutes: data['remainingMinutes'] ?? 300,  // Read from Firestore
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
        totalMinutes: 300,        // Default in error case
        remainingMinutes: 300,    // Default in error case
      );
    }
  }

  /// Copy with method for immutable updates
  UserModel copyWith({
    String? uid,
    String? phoneNumber,
    String? displayName,
    String? email,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    String? profilePictureUrl,
    Map<String, dynamic>? preferences,
    int? totalTranslations,
    int? minutesUsed,
    String? status,
    int? totalMinutes,        // NEW: Support updates to totalMinutes
    int? remainingMinutes,    // NEW: Support updates to remainingMinutes
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? DateTime.now(), // Update last login when copying
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      preferences: preferences ?? this.preferences,
      totalTranslations: totalTranslations ?? this.totalTranslations,
      minutesUsed: minutesUsed ?? this.minutesUsed,
      status: status ?? this.status,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      remainingMinutes: remainingMinutes ?? this.remainingMinutes,
    );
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

  /// Helper methods for minutes management

  /// Check if user has enough minutes for operation
  bool hasMinutes(int requiredMinutes) {
    return remainingMinutes >= requiredMinutes;
  }

  /// Get formatted remaining time
  String get formattedRemainingTime {
    final hours = remainingMinutes ~/ 60;
    final minutes = remainingMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  /// Get percentage of minutes used
  double get minutesUsedPercentage {
    if (totalMinutes == 0) return 0.0;
    return (totalMinutes - remainingMinutes) / totalMinutes;
  }

  /// Check if user is running low on minutes (less than 20%)
  bool get isLowOnMinutes {
    return remainingMinutes <= (totalMinutes * 0.2);
  }

  /// Check if user is out of minutes
  bool get isOutOfMinutes {
    return remainingMinutes <= 0;
  }

  @override
  String toString() {
    return 'UserModel(uid: $uid, phoneNumber: $phoneNumber, displayName: $displayName, '
        'totalMinutes: $totalMinutes, remainingMinutes: $remainingMinutes, '
        'totalTranslations: $totalTranslations)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;
}
