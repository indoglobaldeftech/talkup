import 'package:firebase_auth/firebase_auth.dart';
import 'package:talkup/app_export.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../api_service/api_controller.dart';
import '../model/user_model.dart';
import 'firestore_service.dart';
import '../../../core/utils/notification_service.dart';

class FirebaseAuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late final ApiController _apiController;
  // Observable current user
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString verificationId = ''.obs;
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  String _phoneNumber = ''; // Store phone number for verification
  
  @override
  void onInit() {
    super.onInit();
    _apiController = Get.find<ApiController>();
    _checkLocalUserData();
    _auth.authStateChanges().listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        printDataLog(key: "FirebaseStatus: ", value: firebaseUser.uid);
        
        // Try to load complete user data from Firestore first
        try {
          final userData = await _firestoreService.getUserData(firebaseUser.uid);
          if (userData != null) {
            // Use Firestore data if available
            currentUser.value = userData;
            print('✅ Loaded user data from Firestore: ${userData.displayName}');
          } else {
            // Fallback to Firebase Auth data
            currentUser.value = UserModel.fromFirebaseUser(firebaseUser);
            print('⚠️ Using Firebase Auth data only');
          }
        } catch (e) {
          print('❌ Error loading user data from Firestore: $e');
          // Fallback to Firebase Auth data
          currentUser.value = UserModel.fromFirebaseUser(firebaseUser);
        }
      } else {
        // Only set to null if no local data exists
        // Check if we already have user data from local storage
        if (currentUser.value == null) {
          // Use a future.delayed to avoid blocking the listener
          Future.microtask(() async {
            await _checkLocalUserData();
          });
        }
      }
    });
  }
  
  /// Check for locally stored user data
  Future<void> _checkLocalUserData() async {
    try {
      final prefs = Get.find<PrefUtils>();
      String? userId = await prefs.getString('user_id');
      String? mobileNumber = await prefs.getString('mobile_number');
      
      // Try to get from SharedPreferences if not found in secure prefs
      if ((userId == null || userId.isEmpty) || (mobileNumber == null || mobileNumber.isEmpty)) {
        final sp = await SharedPreferences.getInstance();
        if (userId == null || userId.isEmpty) {
          userId = sp.getString('user_id')?.toString();
        }
        if (mobileNumber == null || mobileNumber.isEmpty) {
          mobileNumber = sp.getString('mobile_number');
        }
      }
      
      if (userId != null && userId.isNotEmpty && mobileNumber != null && mobileNumber.isNotEmpty) {
        // Create a user model with the stored data
        final now = DateTime.now();
        UserModel user = UserModel(
          uid: userId,
          phoneNumber: mobileNumber,
          displayName: 'User',
          email: '',
          createdAt: now,
          lastLoginAt: now,
          totalMinutes: 300,
          remainingMinutes: 300,
        );
        
        currentUser.value = user;
        print('✅ Loaded user data from local storage: $userId, phone: $mobileNumber');
      } else {
        print('⚠️ No user data found in local storage');
        print('  userId: ${userId ?? "null"}, mobileNumber: ${mobileNumber ?? "null"}');
      }
    } catch (e) {
      print('❌ Error loading user data from local storage: $e');
    }
  }

  /// Send OTP to phone number using custom API
  Future<bool> sendOTP({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
    Function(PhoneAuthCredential)? onAutoVerified,
  }) async {
    try {
      isLoading.value = true;
      _phoneNumber = phoneNumber; // Store phone number for later use

      // Get FCM token
      String? fcmToken = await NotificationService.getFcmTokenFromPreferences();
      fcmToken ??= 'default_token'; // Provide a default if token is not available
      
      // Call custom API to send OTP
      final response = await _apiController.sendOTP(
        phoneNumber: phoneNumber,
        fcmToken: fcmToken,
      );
      
      // Even if response parsing fails, we can still proceed with a default verification ID
      String verId;
      if (response != null && response is Map) {
        // Extract verification ID from response (adjust based on your API)
        verId = response['verificationId'] ?? DateTime.now().millisecondsSinceEpoch.toString();
      } else {
        // Use a default verification ID if response is malformed
        verId = DateTime.now().millisecondsSinceEpoch.toString();
      }
      
      verificationId.value = verId;
      isLoading.value = false;
      onCodeSent(verId);
      return true;
    } catch (e) {
      isLoading.value = false;
      // Even if there's an error, if we got a 200 status code, we should navigate to OTP screen
      if (e.toString().contains('FormatException') && e.toString().contains('OTP sent suc')) {
        // This indicates the OTP was actually sent despite the parsing error
        String verId = DateTime.now().millisecondsSinceEpoch.toString();
        verificationId.value = verId;
        isLoading.value = false;
        onCodeSent(verId);
        return true;
      }
      onError('Failed to send OTP: ${e.toString()}');
      return false;
    }
  }

  /// Verify OTP and sign in using custom API
  Future<bool> verifyOTP({
    required String otp,
    required Function(UserModel) onSuccess,
    required Function(String) onError,
  }) async {
    try {
      if (verificationId.value.isEmpty) {
        onError('Verification ID not found. Please request OTP again.');
        return false;
      }
      isLoading.value = true;
      
      // Get FCM token
      String? fcmToken = await NotificationService.getFcmTokenFromPreferences();
      fcmToken ??= 'default_token'; // Provide a default if token is not available
      
      // Call custom API to verify OTP
      final response = await _apiController.verifyOTP(phoneNumber: _phoneNumber, otp: otp, fcmToken: fcmToken);
      
      // Handle the response correctly based on the actual API response format
      if (response != null) {
        // Check if the response indicates success
        bool isSuccess = (response['status'] == true) || (response['success'] == true);
        
        if (isSuccess) {
          final now = DateTime.now();
          // Create a user model since we're not using Firebase Auth anymore
          // Based on the log: {"status":true,"message":"OTP verified successfully","user":{"id":17,"mobile":"6204592045","profile_status":"0"}}
          UserModel user = UserModel(
            uid: response['user']['id'].toString(),
            phoneNumber: response['user']['mobile'].toString(),
            displayName: 'User',
            email: '',
            createdAt: now,
            lastLoginAt: now,
            totalMinutes: 300,
            remainingMinutes: 300,
          );
          
          // Save user ID and mobile number locally
          final securePrefs = Get.find<PrefUtils>();
          await securePrefs.setValue('user_id', user.uid);
          await securePrefs.setValue('mobile_number', user.phoneNumber);
          final sp = await SharedPreferences.getInstance();
          final parsedUserId = int.tryParse(user.uid);
          if (parsedUserId != null && parsedUserId > 0) {
            await sp.setInt('user_id', parsedUserId);
          }
          await sp.setString('mobile_number', user.phoneNumber);
          
          // Call endOtp API with device information
          try {
            final deviceInfo = await _apiController.getDeviceInfo();
            // Get FCM token
            String? fcmToken = await NotificationService.getFcmTokenFromPreferences();
            fcmToken ??= 'default_token'; // Provide a default if token is not available
            
            await _apiController.endOtp(
              phoneNumber: user.phoneNumber,
              deviceId: deviceInfo['deviceId']!,
              os: deviceInfo['os']!,
              osVersion: deviceInfo['osVersion']!,
              fcmToken: fcmToken,
            );
          } catch (e) {
            print('Error calling endOtp API: $e');
          }
          
          currentUser.value = user;
          isLoading.value = false;
          onSuccess(user);
          return true;
        } else {
          // Handle error response
          String errorMessage = response['message'] ?? response['error'] ?? 'Invalid OTP. Please try again.';
          onError(errorMessage);
          isLoading.value = false;
          return false;
        }
      } else {
        onError('Invalid response from server. Please try again.');
        isLoading.value = false;
        return false;
      }

    } catch (e) {
      isLoading.value = false;
      onError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      currentUser.value = null;
      verificationId.value = '';
      // Clear locally stored user data
      final securePrefs = Get.find<PrefUtils>();
      await securePrefs.setValue('user_id', '');
      await securePrefs.setValue('mobile_number', '');
      final sp = await SharedPreferences.getInstance();
      await sp.remove('user_id');
      await sp.remove('mobile_number');
    } catch (e) {
      print('Sign out error: $e');
    }
  }

  /// Delete account
  Future<bool> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await user.delete();
        currentUser.value = null;
        return true;
      }
      return false;
    } catch (e) {
      print('Delete account error: $e');
      return false;
    }
  }

  /// Check if user is signed in
  bool get isSignedIn => currentUser.value != null;

  /// Get current Firebase user
  User? get firebaseUser => _auth.currentUser;

  /// Refresh user data from local storage
  Future<void> refreshUserData() async {
    await _checkLocalUserData();
  }

  /// Get userBy UUID
  Future<UserModel?> getUser(String uuid){
   return _firestoreService.getUserData(uuid);
  }
  /// Update remaining minutes after usage
  Future<bool> updateRemainingMinutes(String uuid,int minutesUsed){
    print("minutesUsed-- : $minutesUsed");
   return _firestoreService.updateRemainingMinutes(uuid,minutesUsed);
  }

  /// Update remaining minutes after usage
  Future<bool> addMinutesToUser(String uuid,int minutesUsed){
   return _firestoreService.addMinutesToUser(uuid,minutesUsed);
  }

  /// Resend OTP
  Future<bool> resendOTP({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    return await sendOTP(
      phoneNumber: phoneNumber,
      onCodeSent: onCodeSent,
      onError: onError,
    );
  }

  // Method 2: Direct check
  bool checkAuthStatus() {
    if (_auth.currentUser != null) {
      print('✅ User is logged in');
      return true;
    } else {
      print('❌ User is NOT logged in');
      return false;
    }
  }
}