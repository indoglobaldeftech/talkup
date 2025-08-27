import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/image_constant.dart';
import '../../../widgets/custom_image_view.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingScreen extends GetWidget<OnboardingController> {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 80),
              CustomImageView(
                width: 160,
                imagePath: ImageConstant.imgLogo,
              ),
              const SizedBox(height: 30),
              _buildVoiceTranslatorSection(),
              const SizedBox(height: 30),
              _buildScanTranslatorSection(),
              const SizedBox(height: 30),
              _buildPrivacyNotice(),
              const SizedBox(height: 76),
              _buildTermsCheckbox(),
              const SizedBox(height: 24),
              _buildContinueButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceTranslatorSection() {
    return Column(
      children: [
        // Two Mic Icon
        CustomImageView(
          width: 60,
          imagePath: ImageConstant.imTwoMicPNG,
        ),
        const SizedBox(height: 8),
        // Description Text
        Text(
          'Real time Voice Translator\n"Talk Anywhere, any language"',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.black87,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildScanTranslatorSection() {
    return Column(
      children: [
        // Two Scanner Icon
        CustomImageView(
          width: 80,
          imagePath: ImageConstant.imTwoScannerPNG,
        ),
        const SizedBox(height: 8),
        // Description Text
        Text(
          'Real time Scan Translator\n"Talk Any Text, Doc. to Text & Voice"',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.black87,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacyNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(
            Icons.security,
            color: Colors.orange.shade600,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '"TalkUp Services do not store any\nConversation, or Scan text data"',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.orange.shade700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    return Obx(() => InkWell(
      onTap: controller.toggleTermsAcceptance,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: controller.isTermsAccepted.value
                    ? Get.theme.primaryColor
                    : Colors.transparent,
                border: Border.all(
                  color: controller.isTermsAccepted.value
                      ? grayLightColor
                      : Colors.grey.shade400,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: controller.isTermsAccepted.value
                  ? const Icon(
                Icons.check,
                color: blackColor,
                size: 16,
              )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                  children: const [
                    TextSpan(text: 'By Continue using TalkUp, you agree to '),
                    TextSpan(
                      text: 'Policies and Term of use',
                      style: TextStyle(
                        color: grayLightColor,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    TextSpan(text: '.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: 200,
      height: 48,
      child: Obx(() => ElevatedButton(
        onPressed: controller.isContinueEnabled
            ? controller.onContinuePressed
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: controller.continueButtonColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: controller.isTermsAccepted.value ? 2 : 0,
          disabledBackgroundColor: Colors.grey.shade300,
          disabledForegroundColor: grayLightColor,
        ),
        child: controller.isLoading.value
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(grayColor),
          ),
        )
            : Text(
          'Continue',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      )),
    );
  }
}
