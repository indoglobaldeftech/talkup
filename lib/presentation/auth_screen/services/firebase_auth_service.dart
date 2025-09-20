import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:talkup/app_export.dart';
import '../model/user_model.dart';
import 'firestore_service.dart';

class FirebaseAuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Observable current user
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString verificationId = ''.obs;
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  @override
  void onInit() {
    super.onInit();
    _auth.authStateChanges().listen((User? firebaseUser) {
      printDataLog(key: "FirebaseStatus: " , value: firebaseUser!.uid);
      if (firebaseUser != null) {
        currentUser.value = UserModel.fromFirebaseUser(firebaseUser);
      } else {
        currentUser.value = null;
      }
    });
  }

  /// Send OTP to phone number
  Future<bool> sendOTP({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
    Function(PhoneAuthCredential)? onAutoVerified,
  }) async {
    try {
      isLoading.value = true;

      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android only)
          if (onAutoVerified != null) {
            onAutoVerified(credential);
          } else {
            await _signInWithCredential(credential);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          String errorMessage = _getErrorMessage(e);
          onError(errorMessage);
        },
        codeSent: (String verId, int? resendToken) {
          isLoading.value = false;
          verificationId.value = verId;
          onCodeSent(verId);
        },
        codeAutoRetrievalTimeout: (String verId) {
          verificationId.value = verId;
        },
        timeout: const Duration(seconds: 60),
      );

      return true;
    } catch (e) {
      isLoading.value = false;
      onError('Failed to send OTP: ${e.toString()}');
      return false;
    }
  }

  /// Verify OTP and sign in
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
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: otp,
      );
      UserCredential result = await _auth.signInWithCredential(credential);
      if (result.user != null) {
        UserModel user = UserModel.fromFirebaseUser(result.user!);
        currentUser.value = user;
        onSuccess(user);
        isLoading.value = false;
        return true;
      } else {
        onError('Failed to sign in. Please try again.');
        isLoading.value = false;
        return false;
      }
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      String errorMessage = _getErrorMessage(e);
      onError(errorMessage);
      return false;
    } catch (e) {
      isLoading.value = false;
      onError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }

  /// Sign in with credential (for auto-verification)
  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      UserCredential result = await _auth.signInWithCredential(credential);
      if (result.user != null) {
        currentUser.value = UserModel.fromFirebaseUser(result.user!);
      }
    } catch (e) {
      print('Auto sign-in failed: $e');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      currentUser.value = null;
      verificationId.value = '';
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







  /// Get user-friendly error message
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'The phone number format is invalid.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'invalid-verification-code':
        return 'The verification code is invalid.';
      case 'invalid-verification-id':
        return 'The verification ID is invalid.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'operation-not-allowed':
        return 'Phone authentication is not enabled.';
      case 'captcha-check-failed':
        return 'reCAPTCHA verification failed.';
      case 'web-context-already-presented':
        return 'reCAPTCHA popup is already open.';
      case 'web-context-cancelled':
        return 'reCAPTCHA verification was cancelled.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}
