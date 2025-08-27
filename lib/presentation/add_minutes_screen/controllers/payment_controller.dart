import 'package:get/get.dart';
class PaymentController extends GetxController {
  // Observable variables
  final RxInt totalMinutes = 15.obs;  // Default 15 minutes
  final RxDouble pricePerMinute = 33.33.obs;  // 500/15 = 33.33 per minute
  final RxDouble totalAmount = 500.0.obs;
  final RxInt notificationCount = 1.obs;
  final RxBool isProcessingPayment = false.obs;
  // Time selection methods
  void addTime() {
    totalMinutes.value += 15;  // Add 15 minutes
    _calculateTotal();
  }

  void removeTime() {
    if (totalMinutes.value > 15) {  // Minimum 15 minutes
      totalMinutes.value -= 15;  // Remove 15 minutes
      _calculateTotal();
    }
  }

  // Calculate total amount based on minutes
  void _calculateTotal() {
    totalAmount.value = (totalMinutes.value * pricePerMinute.value).roundToDouble();
  }

  // Format time display
  String get formattedTime {
    final minutes = totalMinutes.value;
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours.toString().padLeft(2, '0')} : ${remainingMinutes.toString().padLeft(2, '0')}';
  }

  // Format minutes display
  String get formattedMinutesDisplay {
    final minutes = totalMinutes.value;
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return 'Minutes - ${hours.toString().padLeft(2, '0')} : ${remainingMinutes.toString().padLeft(2, '0')}';
  }

  // Format amount display
  String get formattedAmount {
    return 'Amount - ${totalAmount.value.toInt()}/- INR';
  }

  // Payment processing
  Future<void> processPayment() async {
    isProcessingPayment.value = true;

    try {
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));

      // Show success message
      Get.snackbar(
        'Payment Successful',
        'Your payment of ₹${totalAmount.value.toInt()} has been processed successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.primaryColor,
        colorText: Get.theme.colorScheme.onPrimary,
        duration: const Duration(seconds: 3),
      );

      // Reset or navigate to next screen
      // Get.toNamed('/payment-success');

    } catch (e) {
      Get.snackbar(
        'Payment Failed',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isProcessingPayment.value = false;
    }
  }

  // Notification handling
  void openNotifications() {
    Get.toNamed('/notifications');
    notificationCount.value = 0;  // Reset notification count
  }

  // Drawer/Menu handling
  void openDrawer() {
    Get.toNamed('/drawer');
  }

  @override
  void onInit() {
    super.onInit();
    _calculateTotal();  // Calculate initial total
  }
}
