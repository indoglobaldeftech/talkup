import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:talkup/app_export.dart';
import '../../../api_service/api_controller.dart';

class CounterPaymentController extends GetxController {
  // Observable variables
  final RxInt totalCounters = 12.obs;  // Default 12 counters for ₹5
  final RxDouble pricePerCounter = 0.42.obs;  // ₹5/12 = 0.42 per counter (approximately)
  final RxDouble totalAmount = 5.0.obs;  // ₹5 for 12 counters
  final RxInt notificationCount = 1.obs;
  final RxBool isProcessingPayment = false.obs;
  final prefs = Get.find<PrefUtils>();
  late CFPaymentGatewayService _cfPaymentGatewayService;
  final RxString name = "".obs;
  final RxString phone = "".obs;
  final RxString email = "".obs;
  
  @override
  void onInit() {
    super.onInit();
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
  }

  void addCounters() {
    totalCounters.value += 12;  // Add 12 counters
    _calculateTotal();
  }

  void removeCounters() {
    if (totalCounters.value > 12) {  // Minimum 12 counters
      totalCounters.value -= 12;  // Remove 12 counters
      _calculateTotal();
    }
  }

  // Calculate total amount based on counters
  void _calculateTotal() {
    totalAmount.value = (totalCounters.value * pricePerCounter.value).roundToDouble();
  }

  void continueTalking(){
    Get.offAllNamed(AppRoutes.mainScreen);
  }

  // Format counter display
  String get formattedCounter {
    return 'Counters - ${totalCounters.value}';
  }

  // Format amount display
  String get formattedAmount {
    return 'Amount - ₹${totalAmount.value.toInt()}/-';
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
      
      // Call the backend to create Cashfree counter order
      var response = await apiController.createCashfreeCounterOrder(
        userId: userId,
        amount: totalAmount.value.toInt(),
        counter: totalCounters.value,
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

      // Call the counter_paid_add.php API first
      try {
        // Get the API controller instance
        final apiController = Get.find<ApiController>();

        // Call the counter_paid_add.php API with cashfree reference instead of razorpayId
        await apiController.addPaidCounter(
          userId: userId,
          counter: totalCounters.value.toString(), // Number of counters to add
          amount: totalAmount.value.toInt(), // Amount paid
          ret: totalCounters.value.toString(), // Return same value for counters
          razorpayId: orderId, // Using orderId as reference for Cashfree
        );

        print('Successfully called counter_paid_add.php API');

        // Update the counter display in the chat scan screen after successful payment
        // This will refresh the counter value from the API
        final apiControllerInstance = Get.find<ApiController>();
        String? userIdString = await prefs.getString('user_id');
        if (userIdString != null && userIdString.isNotEmpty) {
          int userId = int.parse(userIdString);
          await apiControllerInstance.getTotalCounter(userId: userId);
        }

        // Show success message
        Get.toNamed(AppRoutes.paymentSuccess);
      } catch (e) {
        print('Error calling counter_paid_add.php API: $e');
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