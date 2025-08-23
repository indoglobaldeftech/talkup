import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:talkup/app_export.dart';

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


  // Add to AuthController class
  final RxString selectedCountryFlag = '🇮🇳'.obs;
  final RxString selectedCountryName = ''.obs;

// Sample countries list
  final List<Map<String, String>> countries = [
    {'name': 'India', 'code': '+91', 'flag': '🇮🇳'},
    {'name': 'United States', 'code': '+1', 'flag': '🇺🇸'},
    {'name': 'United Kingdom', 'code': '+44', 'flag': '🇬🇧'},
    {'name': 'Canada', 'code': '+1', 'flag': '🇨🇦'},
    {'name': 'Australia', 'code': '+61', 'flag': '🇦🇺'},
    {'name': 'Germany', 'code': '+49', 'flag': '🇩🇪'},
    {'name': 'France', 'code': '+33', 'flag': '🇫🇷'},
    {'name': 'Japan', 'code': '+81', 'flag': '🇯🇵'},
    {'name': 'South Korea', 'code': '+82', 'flag': '🇰🇷'},
    {'name': 'China', 'code': '+86', 'flag': '🇨🇳'},
  ];

// Update selected country method
  void updateSelectedCountry(Map<String, String> country) {
    selectedCountryCode.value = country['code'] ?? '+91';
    selectedCountryFlag.value = country['flag'] ?? '🇮🇳';
    selectedCountryName.value = country['name'] ?? 'India';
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
    Get.toNamed(AppRoutes.otpScreen, arguments: phone);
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
