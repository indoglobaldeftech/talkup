import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../api_service/api_base_helper.dart';
import '../api_service/api_config.dart';
import 'package:image_picker/image_picker.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'api_config.dart';
import 'dart:io' show Platform;
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../presentation/auth_screen/services/firebase_auth_service.dart';
import 'package:get/get.dart';


class ApiController {
  
  /// Send OTP using custom API
  Future<dynamic> sendOTP({required String phoneNumber, required String fcmToken}) async {
    // Send OTP without authorization header
    Map<String, String> headers = {};
      
    // Get device information
    final deviceInfoMap = await getDeviceInfo();
      
    if (kDebugMode) {
      print("REQUEST: Sending OTP to phone: $phoneNumber, fcm_token: $fcmToken");
      print("URL: ${baseUrl + sendOtpUrl}");
    }
      
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, sendOtpUrl, {
          'mobile': phoneNumber,
          'device_id': deviceInfoMap['deviceId'] ?? 'unknown',
          'os': deviceInfoMap['os'] ?? 'unknown',
          'os_version': deviceInfoMap['osVersion'] ?? 'unknown',
          'fcm_token': fcmToken,
        }, headers, isNetworkMsg: true);
      
    if (kDebugMode) {
      print("RESPONSE: Send OTP response: $responsesData");
    }
      
    return responsesData;
  }
  
  /// Verify OTP using custom API
  Future<dynamic> verifyOTP({required String phoneNumber, required String otp, required String fcmToken}) async {
    // Verify OTP without authorization header
    Map<String, String> headers = {};
      
    if (kDebugMode) {
      print("REQUEST: Verifying OTP for phone: $phoneNumber with OTP: $otp, fcm_token: $fcmToken");
      print("URL: ${baseUrl + 'otp_verification.php'}");
    }
      
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, 'otp_verification.php', {'phone': phoneNumber, 'otp': otp, 'fcm_token': fcmToken}, headers, isNetworkMsg: true);
      
    if (kDebugMode) {
      print("RESPONSE: Verify OTP response: $responsesData");
    }
      
    return responsesData;
  }
  
  /// End OTP flow with device information and FCM token
  Future<dynamic> endOtp({required String phoneNumber, required String deviceId, required String os, required String osVersion, required String fcmToken}) async {
    // Send device information to end_otp.php
    Map<String, String> headers = {};
      
    if (kDebugMode) {
      print("REQUEST: Ending OTP for phone: $phoneNumber, device_id: $deviceId, fcm_token: $fcmToken");
      print("URL: ${baseUrl + endOtpUrl}");
    }
      
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, endOtpUrl, {
          'mobile': phoneNumber,
          'device_id': deviceId,
          'os': os,
          'os_version': osVersion,
          'fcm_token': fcmToken,
        }, headers, isNetworkMsg: true);
      
    if (kDebugMode) {
      print("RESPONSE: End OTP response: $responsesData");
    }
      
    return responsesData;
  }
  
  /// Get total time from API
  Future<dynamic> getTotalTime({required int userId}) async {
    // Get total time without authorization header
    Map<String, String> headers = {};
    
    if (kDebugMode) {
      print("REQUEST: Getting total time for user ID: $userId");
      print("URL: ${baseUrl + getTotalTimeUrl}?user_id=$userId");
    }
    
    var responsesData = await ApiBaseHelper()
        .getApiCall('${getTotalTimeUrl}?user_id=$userId', true, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Total time data for user ID $userId: $responsesData");
    }
    
    return responsesData;
  }
  
  /// Add free minutes to user
  Future<dynamic> addFreeMinutes({required int userId, required String freeTime}) async {
    // Add free minutes without authorization header
    Map<String, String> headers = {};
    
    if (kDebugMode) {
      print("REQUEST: Adding free time $freeTime for user ID: $userId");
      print("URL: ${baseUrl + addFreeMinutesUrl} with params user_id=$userId&free_time=$freeTime");
    }
    
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, addFreeMinutesUrl, {
          'user_id': userId.toString(),
          'free_time': freeTime,
        }, headers, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Add free minutes response for user ID $userId: $responsesData");
    }
    
    return responsesData;
  }
  
  /// Logout API call
  Future<dynamic> logout({required String mobile, required String deviceId}) async {
    final Map<String, String> formData = {
      'mobile': mobile,
      'device_id': deviceId,
    };
    
    if (kDebugMode) {
      print("REQUEST: Logout for mobile: $mobile, device_id: $deviceId");
      print("URL: ${baseUrl + 'logout.php'}");
    }
    
    var responsesData = await ApiBaseHelper()
        .postFormDataApiCall(true, 'logout.php', formData, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Logout response: $responsesData");
    }
    
    return responsesData;
  }
  
  /// Deduct user time API call
  Future<dynamic> deductUserTime({required int userId, required String time}) async {
    // Deduct user time without authorization header
    Map<String, String> headers = {};
    
    if (kDebugMode) {
      print("REQUEST: Deducting time $time for user ID: $userId");
      print("URL: ${baseUrl + 'deduct_user_time.php'} with params user_id=$userId&time=$time");
    }
    
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, 'deduct_user_time.php', {
          'user_id': userId.toString(),
          'time': time,
        }, headers, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Deduct user time response for user ID $userId: $responsesData");
    }
    return responsesData;
  }
  
  /// Fetch About Us content
  Future<String> fetchAboutUs() async {
    if (kDebugMode) {
      print("REQUEST: Fetch About Us");
      print("URL: ${baseUrl + aboutUsUrl}");
    }
    final responsesData = await ApiBaseHelper().getApiCall(aboutUsUrl, true, isNetworkMsg: true);
    if (kDebugMode) {
      print("RESPONSE: About Us response: $responsesData");
    }
    try {
      final map = responsesData as Map;
      final status = map['status'];
      if (status == true || status == 'true') {
        final data = map['data'] ?? {};
        final desc = data['description'] ?? '';
        return desc.toString();
      } else {
        throw Exception(map['message']?.toString() ?? 'Failed to load About Us');
      }
    } catch (e) {
      final body = responsesData.toString();
      final idx = body.indexOf('{');
      if (idx >= 0) {
        final jsonStr = body.substring(idx);
        try {
          final parsed = json.decode(jsonStr);
          final desc = parsed['data']?['description'] ?? '';
          return desc.toString();
        } catch (_) {}
      }
      throw Exception('Failed to parse About Us');
    }
  }
  
  /// Fetch Terms & Conditions content (public, no auth, no body)
  Future<Map<String, String>> fetchTermsAndConditions() async {
    if (kDebugMode) {
      print("REQUEST: Fetch Terms & Conditions");
      print("URL: ${baseUrl + termsAndConditionsUsUrl}");
    }
    final responsesData = await ApiBaseHelper().getApiCall(termsAndConditionsUsUrl, true, isNetworkMsg: true);
    if (kDebugMode) {
      print("RESPONSE: Terms & Conditions response: $responsesData");
    }
    try {
      final map = responsesData as Map;
      final status = map['status'];
      if (status == true || status == 'true') {
        final data = map['data'] ?? {};
        final content = data['content']?.toString() ?? '';
        final updatedAt = data['updated_at']?.toString() ?? '';
        return {'content': content, 'updated_at': updatedAt};
      } else {
        throw Exception(map['message']?.toString() ?? 'Failed to load Terms & Conditions');
      }
    } catch (e) {
      final body = responsesData.toString();
      final idx = body.indexOf('{');
      if (idx >= 0) {
        final jsonStr = body.substring(idx);
        try {
          final parsed = json.decode(jsonStr);
          final content = parsed['data']?['content']?.toString() ?? '';
          final updatedAt = parsed['data']?['updated_at']?.toString() ?? '';
          return {'content': content, 'updated_at': updatedAt};
        } catch (_) {}
      }
      throw Exception('Failed to parse Terms & Conditions');
    }
  }

  /// Fetch Privacy Policy content (public, no auth, no body)
  Future<Map<String, String>> fetchPrivacyPolicy() async {
    if (kDebugMode) {
      print("REQUEST: Fetch Privacy Policy");
      print("URL: ${baseUrl + privacyPolicyUrl}");
    }
    final responsesData = await ApiBaseHelper().getApiCall(privacyPolicyUrl, true, isNetworkMsg: true);
    if (kDebugMode) {
      print("RESPONSE: Privacy Policy raw response: $responsesData");
    }
    try {
      final map = responsesData as Map;
      final status = map['status'];
      if (status == true || status == 'true') {
        final data = map['data'] ?? {};
        final content = data['content']?.toString() ?? '';
        final updatedAt = data['updated_at']?.toString() ?? '';
        return {'content': content, 'updated_at': updatedAt};
      } else {
        throw Exception(map['message']?.toString() ?? 'Failed to load Privacy Policy');
      }
    } catch (e) {
      final body = responsesData.toString();
      final idx = body.indexOf('{');
      if (idx >= 0) {
        final jsonStr = body.substring(idx);
        try {
          final parsed = json.decode(jsonStr);
          final content = parsed['data']?['content']?.toString() ?? '';
          final updatedAt = parsed['data']?['updated_at']?.toString() ?? '';
          return {'content': content, 'updated_at': updatedAt};
        } catch (_) {}
      }
      throw Exception('Failed to parse Privacy Policy');
    }
  }
  
  /// Get device information
  Future<Map<String, String>> getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    
    String deviceId = 'unknown';
    String os = Platform.isAndroid ? 'Android' : Platform.isIOS ? 'iOS' : 'Unknown';
    String osVersion = 'unknown';
    
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        // Use id property which should be available
        deviceId = androidInfo.id ?? 'unknown';
        osVersion = androidInfo.version.release;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? 'unknown';
        osVersion = iosInfo.systemVersion;
      }
    } catch (e) {
      print('Error getting device info: $e');
    }
    
    return {
      'deviceId': deviceId,
      'os': os,
      'osVersion': osVersion,
    };
  }
  
  /// Get total counter from API
  Future<dynamic> getTotalCounter({required int userId}) async {
    // Get total counter without authorization header
    Map<String, String> headers = {};
    
    if (kDebugMode) {
      print("REQUEST: Getting total counter for user ID: $userId");
      print("URL: ${baseUrl}get_total_counter.php");
      print("Request Body: {'user_id': $userId}");
    }
    
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, 'get_total_counter.php', {
          'user_id': userId.toString(),
        }, headers, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Total counter data for user ID $userId: $responsesData");
    }
    
    return responsesData;
  }
  
  /// Counter minus API call
  Future<dynamic> counterMinus({required int userId, required int counter}) async {
    // Counter minus without authorization header
    Map<String, String> headers = {};
    
    if (kDebugMode) {
      print("REQUEST: Calling counter_minus.php for user ID: $userId, counter: $counter");
      print("URL: ${baseUrl}counter_minus.php");
      print("Request Body: {'user_id': $userId, 'counter': $counter}");
    }
    
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, 'counter_minus.php', {
          'user_id': userId.toString(),
          'counter': counter.toString(),
        }, headers, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: counter_minus.php response: $responsesData");
    }
    
    return responsesData;
  }
  
  /// Add paid minutes to user
  Future<dynamic> addPaidMinutes({
    required int userId,
    required String time,
    required int amount,
    required String ret,
    required String razorpayId, // This can be used for any payment gateway ID
  }) async {
    // Add paid minutes with authorization header
    if (kDebugMode) {
      print("REQUEST: Adding paid minutes for user ID: $userId, time: $time, amount: $amount, razorpayId: $razorpayId");
      print("URL: ${baseUrl + 'paid_time_add.php'}");
    }
    
    final Map<String, String> formData = {
      'user_id': userId.toString(),
      'time': time,
      'amount': amount.toString(),
      'ret': ret,
      'razorpay_id': razorpayId,
    };
    
    var responsesData = await ApiBaseHelper()
        .postFormDataApiCall(true, 'paid_time_add.php', formData, isNetworkMsg: true);
    if (kDebugMode) {
      print("RESPONSE: Add paid minutes response: $responsesData");
    }
    return responsesData;
  }

  /// Add paid counter to user
  Future<dynamic> addPaidCounter({
    required int userId,
    required String counter,
    required int amount,
    required String ret,
    required String razorpayId, // This can be used for any payment gateway ID
  }) async {
    // Add paid counter without authorization header
    Map<String, String> headers = {};
    
    if (kDebugMode) {
      print("REQUEST: Adding paid counter for user ID: $userId, counter: $counter, amount: $amount, razorpayId: $razorpayId");
      print("URL: ${baseUrl + 'counter_paid_add.php'}");
      print("Request Body: {\"user_id\": $userId, \"counter\": $counter, \"amount\": $amount, \"ret\": \"$ret\", \"razorpay_id\": \"$razorpayId\"}");
    }
    final Map<String, String> formData = {
      'user_id': userId.toString(),
      'counter': counter,
      'amount': amount.toString(),
      'ret': ret,
      'razorpay_id': razorpayId,
    };
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, 'counter_paid_add.php', formData, headers, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Add paid counter response: $responsesData");
    }
    return responsesData;
  }

  /// Submit user rating API call
  Future<dynamic> submitRating({required int userId, required int rating, required String review}) async {
    if (kDebugMode) {
      print("REQUEST: Submitting rating for user ID: $userId, rating: $rating, review: $review");
      print("REQUEST PAYLOAD: {'user_id': $userId, 'rating': $rating, 'review': '$review'}");
      print("Types: user_id=${userId.runtimeType}, rating=${rating.runtimeType}, review=${review.runtimeType}");
      print("URL: ${baseUrl + addFeedbackUrl}");
    }

    // Send as application/x-www-form-urlencoded so PHP parses POST fields
    final Map<String, String> formData = {
      'user_id': userId.toString(),
      'rating': rating.toString(),
      'review': review,
    };

    var responsesData = await ApiBaseHelper()
        .postFormDataApiCall(true, addFeedbackUrl, formData, isNetworkMsg: true);

    if (kDebugMode) {
      print("RESPONSE: Submit rating API raw response: $responsesData");
    }

    return responsesData;
  }

  /// Fetch Disclaimer content (public GET, no headers or body)
  Future<Map<String, String>> fetchDisclaimer() async {
    if (kDebugMode) {
      print("REQUEST: Fetch Disclaimer");
      print("URL: ${baseUrl + disclaimerUrl}");
    }
    final response = await http.get(Uri.parse(baseUrl + disclaimerUrl));
    if (kDebugMode) {
      print("statusCode=========>>>> ${response.statusCode}");
      print("rawResponseBody=========>>>> ${response.body}");
    }
    String body = response.body.toString();
    final idx = body.indexOf('{');
    if (idx >= 0) {
      body = body.substring(idx);
    }
    final parsed = json.decode(body);
    final data = parsed['data'] ?? {};
    final content = data['content']?.toString() ?? '';
    final createdAt = data['created_at']?.toString() ?? data['updated_at']?.toString() ?? '';
    return {'content': content, 'created_at': createdAt};
  }
  
  /// Submit help and support request
  Future<dynamic> submitHelpRequest({required int userId, required String category, required String message}) async {
    if (kDebugMode) {
      print("REQUEST: Submitting help and support request");
      print("URL: ${baseUrl + helpAndSupportUrl}");
      print("Request Payload: {'user_id': $userId, 'category': '$category', 'message': '$message'}");
    }
    
    // Prepare form data for the API call
    final Map<String, String> formData = {
      'user_id': userId.toString(),
      'category': category,
      'message': message,
    };
    
    var responsesData = await ApiBaseHelper()
        .postFormDataApiCall(true, helpAndSupportUrl, formData, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Help and support API raw response: $responsesData");
    }
    
    return responsesData;
  }

  /// Add free counter to user
  Future<dynamic> addFreeCounter({required String userId, required String counter}) async {
    // Add free counter without authorization header
    Map<String, String> headers = {};
    
    if (kDebugMode) {
      print("REQUEST: Adding free counter \$counter for user ID: \$userId");
      print("URL: \${baseUrl + addFreeCounterUrl}");
      print("Request Body: {'user_id': \$userId, 'counter': \$counter}");
    }
    
    var responsesData = await ApiBaseHelper()
        .postApiCallWithCustomHeaders(true, addFreeCounterUrl, {
      'user_id': userId,  // Send as string as per user requirement
      'counter': counter,
    }, headers, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Add free counter response for user ID \$userId: \$responsesData");
    }
    
    return responsesData;
  }

  /// Create Cashfree order for time purchase
  Future<Map<String, dynamic>?> createCashfreeTimeOrder({
    required int userId,
    required int amount,
  }) async {
    try {
      if (kDebugMode) {
        print("REQUEST: Creating Cashfree time order for user ID: $userId, amount: $amount");
        print("URL: ${baseUrl}paid_time_add.php");
      }
      
      var responsesData = await ApiBaseHelper()
          .postApiCall(true, 'paid_time_add.php', {
        'user_id': userId.toString(),
        'amount': amount.toString(),
      }, true, isNetworkMsg: true); // Pass true for isHeader to include auth token
      
      if (kDebugMode) {
        print("RESPONSE: Create Cashfree time order response: $responsesData");
      }
      
      // Check if response is successful
      if (responsesData != null && responsesData is Map && responsesData['status'] == true) {
        return responsesData as Map<String, dynamic>;
      } else {
        print('Error: Failed to create Cashfree time order');
        return null;
      }
    } catch (e) {
      print('Error creating Cashfree time order: $e');
      return null;
    }
  }

  /// Get notifications for a user
  Future<dynamic> getNotifications({required int userId}) async {
    if (kDebugMode) {
      print("REQUEST: Getting notifications for user ID: $userId");
      print("URL: ${baseUrl + getNotificationUrl}?user_id=${userId}");
    }
    
    // Get the authentication token from Firebase
    String? token;
    try {
      final authService = Get.find<FirebaseAuthService>();
      final firebaseUser = authService.firebaseUser;
      if (firebaseUser != null) {
        token = await firebaseUser.getIdToken();
      }
    } catch (e) {
      print('Error getting auth token: $e');
    }
    
    // Fallback: try to get token from local storage if Firebase token is not available
    if (token == null || token.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString('auth_token') ?? '';
      } catch (e) {
        print('Error getting token from shared preferences: $e');
      }
    }
    
    var responsesData = await ApiBaseHelper()
        .getApiCall('${getNotificationUrl}?user_id=${userId}', true, savedToken: token, isHeader: true, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Get notifications response for user ID $userId: $responsesData");
    }
    
    return responsesData;
  }

  /// Create Cashfree order for counter purchase
  Future<Map<String, dynamic>?> createCashfreeCounterOrder({
    required int userId, required int amount, required int counter}) async {
    try {
      if (kDebugMode) {
        print("REQUEST: Creating Cashfree counter order for user ID: $userId, amount: $amount, counter: $counter");
        print("URL: ${baseUrl}counter_paid_add.php");
      }
      
      var responsesData = await ApiBaseHelper()
          .postApiCall(true, 'counter_paid_add.php', {
        'user_id': userId.toString(),
        'amount': amount.toString(),
        'counter': counter.toString(),
      }, true, isNetworkMsg: true); // Pass true for isHeader to include auth token
      
      if (kDebugMode) {
        print("RESPONSE: Create Cashfree counter order response: $responsesData");
      }
      
      // Check if response is successful
      if (responsesData != null && responsesData is Map && responsesData['status'] == true) {
        return responsesData as Map<String, dynamic>;
      } else {
        print('Error: Failed to create Cashfree counter order');
        return null;
      }
    } catch (e) {
      print('Error creating Cashfree counter order: $e');
      return null;
    }
  }
  
  /// Delete a notification
  Future<dynamic> deleteNotification({required int userId, required int notificationId}) async {
    if (kDebugMode) {
      print("REQUEST: Deleting notification ID: $notificationId for user ID: $userId");
      print("URL: ${baseUrl + deleteNotificationUrl}");
      print("Request Body: {'user_id': $userId, 'id': $notificationId}");
    }
    
    // Send as form data instead of JSON
    var responsesData = await ApiBaseHelper()
        .postFormDataApiCall(true, deleteNotificationUrl, {
          'user_id': userId.toString(),
          'id': notificationId.toString(),
        }, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Delete notification response: $responsesData");
    }
    
    return responsesData;
  }
  
  /// Mark a notification as read (single)
  Future<dynamic> markNotificationAsRead({required int userId, required int notificationId}) async {
    if (kDebugMode) {
      print("REQUEST: Marking notification ID: $notificationId as read for user ID: $userId");
      print("URL: ${baseUrl + markNotificationAsReadUrl}");
      print("Request Body: {'user_id': $userId, 'id': '$notificationId'}");
    }
    
    // Send as form data instead of JSON
    var responsesData = await ApiBaseHelper()
        .postFormDataApiCall(true, markNotificationAsReadUrl, {
          'user_id': userId.toString(),
          'id': notificationId.toString(),
        }, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Mark notification as read response: $responsesData");
    }
    
    return responsesData;
  }
  
  /// Mark multiple notifications as read
  Future<dynamic> markMultipleNotificationsAsRead({required int userId, required List<int> notificationIds}) async {
    if (kDebugMode) {
      print("REQUEST: Marking notifications IDs: ${notificationIds.join(',')} as read for user ID: $userId");
      print("URL: ${baseUrl + markNotificationAsReadUrl}");
      print("Request Body: {'user_id': $userId, 'id': '${notificationIds.join(',')}'");
    }
    
    // Send as form data instead of JSON
    var responsesData = await ApiBaseHelper()
        .postFormDataApiCall(true, markNotificationAsReadUrl, {
          'user_id': userId.toString(),
          'id': notificationIds.join(','),
        }, isNetworkMsg: true);
    
    if (kDebugMode) {
      print("RESPONSE: Mark multiple notifications as read response: $responsesData");
    }
    
    return responsesData;
  }
}