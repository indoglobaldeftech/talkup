import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'dart:async';

import '../../../routes/app_routes.dart';

class OtpController extends GetxController {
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
    String otp = otpController.text.trim();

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
    Get.offAllNamed(AppRoutes.chatScreen);
  }

  // Resend OTP
  Future<void> resendOTP() async {
    if (!canResend.value) return;

  }
}
