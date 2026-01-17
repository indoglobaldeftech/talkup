import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

import '../../../core/constants/constants.dart';
import '../../../core/utils/debug_helper.dart';
import '../../../core/utils/pref_utils.dart';
import '../../../routes/app_routes.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class OtpController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  late FirestoreService _firestoreService;
  final TextEditingController otpController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxBool isResending = false.obs;
  final RxInt countdown = 60.obs;
  final RxBool canResend = false.obs;
  final prefs = Get.find<PrefUtils>();

  Timer? _timer;
  String phoneNumber = '';

  @override
  void onInit() {
    super.onInit();
    phoneNumber = Get.arguments ?? '';
    startCountdown();
    // Listen to auth state changes
    try {
      _firestoreService = Get.find<FirestoreService>();
    } catch (e) {
      // Create a fallback instance
      _firestoreService = FirestoreService();
    }
  }

  @override
  void onClose() {
    otpController.dispose();
    _timer?.cancel();
    super.onClose();
  }

  // Start countdown timer
  void startCountdown() {
    canResend.value = false;
    countdown.value = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown.value > 0) {
        countdown.value--;
      } else {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  // Verify OTP
  Future<void> verifyOTP() async {
    isLoading.value = false;
    String otp = otpController.text.trim();
    try {
      if (otp.isEmpty || otp.length != 6) {
        Get.snackbar(
          'Error',
          'Please enter valid 6-digit OTP',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      _authService.verifyOTP(
        otp: otp,
        onSuccess: (user) {
          FirestoreDebugHelper.debugUserData(user);
          _firestoreService.saveUserData(user);
          Get.snackbar('Success', 'Account created and data saved!');
          prefs.setValue(uuid, user.uid);
          // Pop the current screen on success as per user preference
          Get.back();
          // Navigate to main screen after successful verification
          Get.offAllNamed(AppRoutes.mainScreen);
        },
        onError: (error) {
          Get.snackbar(
            'Error',
            error,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade200,
            colorText: Colors.white,
          );
        },
      );
    } catch (e) {
      // Get.snackbar(
      //   'Error',
      //   e.toString(),
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red.shade200,
      //   colorText: Colors.white,
      // );
    } finally {
      isLoading.value = false;
    }
  }

  // Resend OTP
  Future<void> resendOTP() async {
    if (!canResend.value) return;
    startCountdown();
    _authService.resendOTP(phoneNumber: phoneNumber, onCodeSent: (p0) {

    }, onError: (p0) {

    },);
  }
}
