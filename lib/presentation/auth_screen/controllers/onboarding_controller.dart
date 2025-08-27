import 'dart:ui';

import 'package:get/get.dart';
import 'package:talkup/app_export.dart';

import '../../../routes/app_routes.dart';

class OnboardingController extends GetxController {
  // Observable variables
  final RxBool isTermsAccepted = false.obs;
  final RxBool isLoading = false.obs;

  // Toggle terms checkbox
  void toggleTermsAcceptance() {
    isTermsAccepted.value = !isTermsAccepted.value;
  }

  // Handle continue button press
  Future<void> onContinuePressed() async {
    if (!isTermsAccepted.value) {
      Get.snackbar(
        'Terms Required',
        'Please accept the terms and policies to continue',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    isLoading.value = true;

    try {
      // Simulate processing/API call
      await Future.delayed(const Duration(seconds: 2));
      // Navigate to next screen (main app or chat screen)
      Get.offAllNamed(AppRoutes.mainScreen);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Handle terms and policies navigation
  void openTermsAndPolicies() {
    Get.toNamed('/terms-and-policies');
  }

  // Get continue button color based on terms acceptance
  Color get continueButtonColor {
    return isTermsAccepted.value ? grayColor : Get.theme.disabledColor;
  }

  // Check if continue button should be enabled
  bool get isContinueEnabled => isTermsAccepted.value && !isLoading.value;
}
