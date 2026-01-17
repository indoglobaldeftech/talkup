import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/counter_payment_controller.dart';

class CounterPaymentScreen extends GetWidget<CounterPaymentController> {
  const CounterPaymentScreen({super.key});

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

          // Add Counters Title
          Text(
            'Add Scan Counters',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 20),

          // Counter Selection Controls
          _buildCounterControls(),

          const SizedBox(height: 40),

          // Total Section
          _buildTotalSection(),
          const SizedBox(height: 20),
          // Pay Now Button
          _buildPayButton(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCounterControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Remove Counter Button
        GestureDetector(
          onTap: controller.removeCounters,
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

        // Counter Display
        Obx(() => Text(
              '${controller.totalCounters.value}',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            )),

        const SizedBox(width: 15),

        // Add Counter Button
        GestureDetector(
          onTap: controller.addCounters,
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
              controller.formattedCounter,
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
        const SizedBox(height: 10),
        Text(
          '₹5 = 12 Scan Counters',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          'Each + adds 12 more counters',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPayButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Obx(() => ElevatedButton(
            onPressed: controller.isProcessingPayment.value ? null : controller.processPayment,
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
                    'Pay Now',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          )),
    );
  }
}