import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:talkup/core/constants/colors.dart';
import '../../../core/constants/image_constant.dart';
import '../../../widgets/custom_image_view.dart';
import '../controllers/payment_controller.dart';

class PaymentSuccess extends GetWidget<PaymentController> {
  const PaymentSuccess({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          const SizedBox(height: 120),
          CustomImageView(
            width: 160,
            imagePath: ImageConstant.imSuccePayment,
          ),
          const SizedBox(height: 15,),
          // Pay Now Button
          Obx(()=> Text(
           '${controller.totalMinutes} minutes added',
           style: GoogleFonts.poppins(
             fontSize: 16,
             fontWeight: FontWeight.w700,
           ),
           textAlign: TextAlign.center,
         ),),
          const SizedBox(height: 8,),
          Text(
            'Payment received',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 100,),
          _buildPayButton(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTimeControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Remove Time Button
        GestureDetector(
          onTap: controller.removeTime,
          child: Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xffd4e4ff),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.remove,
              color: Colors.black54,
              size: 20,
            ),
          ),
        ),

        const SizedBox(width: 15),

        // Time Display
        Obx(() => Text(
          controller.formattedTime,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        )),

        const SizedBox(width: 15),

        // Add Time Button
        GestureDetector(
          onTap: controller.addTime,
          child: Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xffd4e4ff),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add,
              color: Colors.black54,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalSection() {
    return Column(
      children: [
        Text(
          'Total',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 5),
        Obx(() => Text(
          controller.formattedMinutesDisplay,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        )),
        Obx(() => Text(
          controller.formattedAmount,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        )),
      ],
    );
  }

  Widget _buildPayButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Obx(() => ElevatedButton(
        onPressed: controller.isProcessingPayment.value ? null : controller.continueTalking,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 2,
        ),
        child: controller.isProcessingPayment.value
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : Text(
          'Continue talking',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      )),
    );
  }
}
