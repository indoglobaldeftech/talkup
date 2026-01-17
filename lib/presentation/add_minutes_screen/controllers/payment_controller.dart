import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:talkup/app_export.dart';
import '../../auth_screen/services/firebase_auth_service.dart';
import '../../../api_service/api_controller.dart';

class PaymentController extends GetxController {
  // Observable variables
  final RxInt totalMinutes = 15.obs;  // Default 15 minutes
  final RxDouble pricePerMinute = 33.33.obs;  // 500/15 = 33.33 per minute
  final RxDouble totalAmount = 500.0.obs;
  final RxInt notificationCount = 1.obs;
  final RxBool isProcessingPayment = false.obs;
  final prefs = Get.find<PrefUtils>();
  late CFPaymentGatewayService _cfPaymentGatewayService;
  final FirebaseAuthService authService = Get.find<FirebaseAuthService>();
  final RxString name = "".obs;
  final RxString phone = "".obs;
  final RxString email = "".obs;
  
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

  void continueTalking(){
    Get.offAllNamed(AppRoutes.mainScreen);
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
      // Ensure user data is loaded before opening Cashfree
      loadUserdata();
      openCashfreePayment();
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
    loadUserdata(); // Load user data on initialization
    /// Cashfree Payment Gateway Setup....
    _cfPaymentGatewayService = CFPaymentGatewayService();
    _cfPaymentGatewayService.setCallback(_handlePaymentSuccess, _handlePaymentError);
    /// end
  }

  void loadUserdata() async {
    // Get user ID from local storage
    var userID = await prefs.getString(uuid);
    if (userID != null && userID.isNotEmpty) {
      name.value = await prefs.getString('user_name') ?? 'User';
    }
    
    // Get phone number and email directly from local storage
    phone.value = await prefs.getString('mobile_number') ?? '';
    email.value = await prefs.getString('user_email') ?? '';
    
    // If no email is stored, try to get it from Firebase user as fallback
    if (email.value.isEmpty) {
      var userID = await prefs.getString(uuid);
      if (userID != null && userID.isNotEmpty) {
        var userData = await authService.getUser(userID);
        if (userData != null && userData.email != null && userData.email!.isNotEmpty) {
          email.value = userData.email!;
        }
      }
    }
  }

  // Create Cashfree order on backend
  Future<Map<String, dynamic>?> _createCashfreeOrder() async {
    try {
      // Get the API controller instance
      final apiController = Get.find<ApiController>();
      
      // Get user ID from local storage
      var userID = await prefs.getString(uuid);
      if (userID == null || userID.isEmpty) {
        print('Error: User ID not found');
        return null;
      }
      
      int userId = int.tryParse(userID) ?? 0;
      if (userId == 0) {
        print('Error: Invalid user ID');
        return null;
      }
      
      // Call the backend to create Cashfree time order
      var response = await apiController.createCashfreeTimeOrder(
        userId: userId,
        amount: totalAmount.value.toInt(),
      );
      
      return response;
    } catch (e) {
      print('Error creating Cashfree order: $e');
      return null;
    }
  }
  
  // Cashfree payment processing
  void openCashfreePayment() async {
    try {
      // Ensure the Cashfree service is initialized
      if (_cfPaymentGatewayService == null) {
        _cfPaymentGatewayService = CFPaymentGatewayService();
        _cfPaymentGatewayService.setCallback(_handlePaymentSuccess, _handlePaymentError);
      }
      
      // First create an order on your backend
      var orderResponse = await _createCashfreeOrder();
      if (orderResponse == null || orderResponse['status'] != true) {
        Get.snackbar(
          'Order Creation Failed',
          'Unable to create payment order. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Get.theme.colorScheme.onError,
        );
        return;
      }
      
      // Extract order ID and payment session ID from the response
      String orderId = orderResponse['order_id'] ?? '';
      String paymentSessionId = orderResponse['payment_session_id'] ?? '';
      
      if (orderId.isEmpty || paymentSessionId.isEmpty) {
        Get.snackbar(
          'Order Creation Failed',
          'Invalid order data received from server. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Get.theme.colorScheme.onError,
        );
        return;
      }
      
      // Create the Cashfree session
      CFSession? session = CFSessionBuilder()
          .setEnvironment(CFEnvironment.SANDBOX) // Use SANDBOX for testing, PRODUCTION for live
          .setOrderId(orderId)
          .setPaymentSessionId(paymentSessionId) // This should be the actual payment session ID from your backend
          .build();
      
      // Verify session was created successfully
      if (session == null) {
        Get.snackbar(
          'Session Creation Failed',
          'Unable to create payment session. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Get.theme.colorScheme.onError,
        );
        return;
      }
      
      if (session != null) {
        var cfWebCheckout = CFWebCheckoutPaymentBuilder()
            .setSession(session)
            .build();
        
        _cfPaymentGatewayService.doPayment(cfWebCheckout);
      }
    } catch (e) {
      debugPrint('Error in openCashfreePayment: $e');
      Get.snackbar(
        'Payment Error',
        'Error initiating payment. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    }
  }

  Future<void> _handlePaymentSuccess(String orderId) async {
    //Payment successful
    var userID = await prefs.getString(uuid);
    if (userID != null && userID.isNotEmpty) {
      int userId = int.tryParse(userID) ?? 0;

      // Call the paid_time_add.php API first
      try {
        // Convert minutes to HH:MM:SS format
        int totalSeconds = totalMinutes.value * 60;
        int hours = totalSeconds ~/ 3600;
        int minutes = (totalSeconds % 3600) ~/ 60;
        int seconds = totalSeconds % 60;
        String timeInHHMMSS = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

        // Get the API controller instance
        final apiController = Get.find<ApiController>();

        // Call the paid_time_add.php API with cashfree reference instead of razorpayId
        await apiController.addPaidMinutes(
          userId: userId,
          time: timeInHHMMSS,
          amount: totalAmount.value.toInt(),
          ret: totalMinutes.value.toString(),
          razorpayId: orderId, // Using orderId as reference for Cashfree
        );

        print('Successfully called paid_time_add.php API');

        // Show success message
        Get.toNamed(AppRoutes.paymentSuccess);
      } catch (e) {
        print('Error calling paid_time_add.php API: $e');
        Get.snackbar(
          'Payment Processing Failed',
          'Error processing payment. Please contact support.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } else {
      Get.snackbar(
        'User Error',
        'User ID not found. Please login again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  void _handlePaymentError(CFErrorResponse errorResponse, String orderId) {
    // Payment failed
    print("Cashfree Payment Error: ${errorResponse.getMessage()}");
    Get.snackbar(
      'Payment Failed',
      errorResponse.getMessage() ?? 'Payment failed',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
    );
  }

  // This method is no longer needed for Cashfree but keeping for compatibility
  void _handleExternalWallet(dynamic response) {
    // External wallet selected
    print("External Wallet: ${response}");
  }

}