import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthController extends GetxController {
  final TextEditingController phoneController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString phoneNumber = ''.obs;
  final selectedCountry = 'India'.obs;
  final selectedCountryCode = '+91'.obs;
  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }

  // Validate phone number
  bool validatePhoneNumber(String phone) {
    if (phone.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter phone number',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (phone.length != 10) {
      Get.snackbar(
        'Error',
        'Please enter valid 10-digit phone number',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  // Send OTP
  Future<void> sendOTP() async {
    String phone = phoneController.text.trim();

    if (!validatePhoneNumber(phone)) return;

    try {
      isLoading.value = true;
      phoneNumber.value = phone;

      // Replace with your actual API endpoint
      final response = await http.post(
        Uri.parse('https://your-api.com/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': '+91$phone',
        }),
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          'Success',
          'OTP sent successfully to +91$phone',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to OTP screen
        Get.toNamed('/otp', arguments: phone);
      } else {
        throw Exception('Failed to send OTP');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send OTP. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Show country picker dialog:
  void showCountryPickerDialog(BuildContext context) {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      onSelect: (Country country) {
        selectedCountryCode.value = '+${country.phoneCode}';
      },
    );
  }
}
