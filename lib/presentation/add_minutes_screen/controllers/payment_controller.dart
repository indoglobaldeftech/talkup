import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:talkup/app_export.dart';

import '../../../core/utils/comman_utils.dart';
import '../../auth_screen/services/firebase_auth_service.dart';
class PaymentController extends GetxController {
  // Observable variables
  final RxInt totalMinutes = 15.obs;  // Default 15 minutes
  final RxDouble pricePerMinute = 33.33.obs;  // 500/15 = 33.33 per minute
  final RxDouble totalAmount = 500.0.obs;
  final RxInt notificationCount = 1.obs;
  final RxBool isProcessingPayment = false.obs;
  final prefs = Get.find<PrefUtils>();
  late Razorpay _razorpay;
  final FirebaseAuthService authService = Get.find<FirebaseAuthService>();
  final RxString name = "".obs;
  final RxString phone = "".obs;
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
      openRazorPay();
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
    /// RazorPay....
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    /// end
  }

  void loadUserdata() async {
    var userID  = await prefs.getString(uuid);
    authService.getUser(userID!).then((userData) {
      name.value = userData!.displayName!;
      phone.value = userData!.phoneNumber!;
    },);
  }

  //// razorPay.............
  void openRazorPay() {
    double amountInRupees = double.tryParse(totalAmount.value.toString()) ?? 0.0;
    int amountInPaise = (amountInRupees * 100).toInt();
    var options = {
      'key': 'rzp_test_XIb18DVZE16yCn', // Replace with test key for testing
      'amount': amountInPaise,
      'name': 'talkup',
      'description': 'Pay to Talkup',
      'prefill': {'contact': phone.value, 'email': name.value},
      'external': {
        'wallets': ['paytm']
      }
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    //Payment successful
     printDataLog(key: "Payment Successful:" , value: "${response.paymentId}");
     var userID  = await prefs.getString(uuid);
     authService.addMinutesToUser(userID!, totalMinutes.value).then((value) {
       // Show success message
       Get.snackbar(
         'Minutes Added Successful',
         'Your minutes of ₹${totalMinutes.value.toInt()} has been processed successfully!',
         snackPosition: SnackPosition.BOTTOM,
         backgroundColor: Colors.green.withOpacity(0.8),
         colorText: Colors.white,
         duration: const Duration(seconds: 3),
       );
     },).onError((error, stackTrace) {
       Get.snackbar(
         'Minutes failed to add',
         '$error',
         snackPosition: SnackPosition.BOTTOM,
         backgroundColor: Colors.red.withOpacity(0.8),
         colorText: Colors.white,
         duration: const Duration(seconds: 3),
       );
     },);

  }

  void _handlePaymentError(PaymentFailureResponse response) {
    // Payment failed
    print("Payment Error: ${response.code} | ${response.message}");

  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // External wallet selected
    print("External Wallet: ${response.walletName}");
  }

}
