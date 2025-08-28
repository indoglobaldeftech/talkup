import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'dart:async';

import '../../../core/utils/comman_utils.dart';
import '../../../core/utils/debug_helper.dart';
import '../../../routes/app_routes.dart';
import '../services/firebase_auth_service.dart';

class OtpController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();

  final TextEditingController otpController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxBool isResending = false.obs;
  final RxInt countdown = 60.obs;
  final RxBool canResend = false.obs;

  Timer? _timer;
  String phoneNumber = '';

  @override
  void onInit() {
    super.onInit();
    phoneNumber = Get.arguments ?? '';
    startCountdown();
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
          'Please enter valid 4-digit OTP',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      _authService.verifyOTP(
        otp: otp,
        onSuccess: (user) {
          // User data has been automatically saved to Firestore
          /*printDataLog(key: "Message",value: '✅ OTP verified and user data saved to Firestore');
          printDataLog(key: "User UID",value: '${user.uid}');
          printDataLog(key: "User Phone",value: '${user.phoneNumber}');
          Get.toNamed(AppRoutes.onboarding);*/
          // Debug user data
          FirestoreDebugHelper.debugUserData(user);
          // Show success message
          Get.snackbar('Success', 'Account created and data saved!');
          Get.toNamed(AppRoutes.onboarding);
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
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade200,
        colorText: Colors.white,
      );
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
