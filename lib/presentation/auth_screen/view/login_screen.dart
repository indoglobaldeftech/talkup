import 'package:flutter/services.dart';
import '../../../app_export.dart';
import '../../../widgets/custom_image_view.dart';
import '../../../widgets/custom_text_form_field.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends GetWidget<AuthController> {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find<AuthController>();
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: CustomBackground(
        widgetChild: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(bottom: keyboardHeight),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: keyboardHeight > 0 ? 20 : 20),
                          // Logo - smaller when keyboard is visible
                          CustomImageView(
                            width: 160,
                            imagePath: ImageConstant.imgLogo,
                          ),
                          const SizedBox(height: 60),
                          // Welcome Text
                          const Text(
                            'Get Started',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Sign up or log in with your mobile number',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: blackColor,
                            ),
                          ),
                          const SizedBox(height: 60),
                          // Phone Number Input
                          Obx(() => CustomTextFormField(
                                controller: controller.phoneController,
                                hintText: "Enter mobile number",
                                labelText: "",
                                fillColor: Colors.grey.shade300,
                                labelStyle: const TextStyle(color: blackColor),
                                height: 50,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                textInputType: TextInputType.phone,
                                prefix: _buildCountryCodePicker(context, controller),
                                prefixConstraints: const BoxConstraints(
                                  minWidth: 0,
                                  minHeight: 0,
                                ),
                              )),

                          const SizedBox(height: 32),

                          // Send OTP Button
                          Obx(() => Container(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  grayColor, // Dark blue
                                  grayColor, // Medium blue
                                  grayColor, // Light blue
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF20224A).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: controller.isLoading.value ? null : () => controller.sendOTP(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent, // Make background transparent
                                foregroundColor: Colors.white,
                                shadowColor: Colors.transparent, // Remove default shadow
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0, // Remove elevation to avoid double shadow
                              ),
                              child: controller.isLoading.value
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                                  : const Text(
                                'Send OTP',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )),
                          SizedBox(height: 10,),
                          Text(
                            'We will send an SMS with a one-time code. Carrier rates may apply.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),


                          // Spacer that works with scrolling
                          if (keyboardHeight == 0) const Spacer(),
                          if (keyboardHeight > 0) const SizedBox(height: 20),

                          // Footer
                         //_buildFooterSection(),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Country code picker with enhanced UI
  Widget _buildCountryCodePicker(BuildContext context, AuthController controller) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        _showCountryPickerDialog(context, controller);
      },
      child: Container(
        padding: const EdgeInsets.only(left: 5,right: 2),
        margin: const EdgeInsets.only(right: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Country flag (if available in controller)
            if (controller.selectedCountryFlag.value.isNotEmpty) ...[
              Text(
                controller.selectedCountryFlag.value,
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 6),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                controller.selectedCountryCode.value,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            // const SizedBox(width: 4),
            // Icon(
            //   Icons.keyboard_arrow_down,
            //   size: 20,
            //   color: Colors.grey.shade600,
            // ),
          ],
        ),
      ),
    );
  }

  /// Enhanced country picker dialog
  void _showCountryPickerDialog(BuildContext context, AuthController controller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxHeight: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: blueColorDark,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.language, color: Colors.white),
                      const SizedBox(width: 8),
                      const Text(
                        'Select Country',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: countries?.length ?? 0,
                    itemBuilder: (context, index) {
                      final country = countries![index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade50,
                          child: Text(
                            country['flag'] ?? '🌐',
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                        title: Text(
                          country['name'] ?? 'Unknown',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            country['code'] ?? '+0',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: blackColor,
                            ),
                          ),
                        ),
                        onTap: () {
                          controller.updateSelectedCountry(country);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Footer section with terms
  Widget _buildFooterSection() {
    return Container(
      margin: const EdgeInsets.only(top: 20, bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.security, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(
                'Your data is secure with us',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'By continuing, you agree to our Terms & Privacy Policy',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
