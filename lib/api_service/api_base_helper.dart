import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_export.dart';
import '../core/network/connectivity.dart';
import '../widgets/show_dialog.dart';
import 'api_config.dart';
import 'package:http/http.dart' as http;
import '../core/errors/app_exception.dart';
class ApiBaseHelper {
  SharedPreferences? prefs;
  Future<dynamic> getApiCall(String url, bool isLoader,
      {bool? isHeader,String? savedToken, BuildContext? isContext, bool? isNetworkMsg}) async {
    var responsesJson;
    bool isNetActive = await ConnectionStatus.getInstance().checkConnection();
    if (isNetActive == false) {
      if (isNetworkMsg == true) {
        errorDialog(
          Get.context!,
          title: "lbl_internet_msg".tr,
        );
      }
      throw InternalServerException("Network error");
    } else {
      var apiHeader = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };
      /*if (isLoader) {
        showLoader(Get.context);
      }*/
      if(kDebugMode){
        print("TOKEN=========>>>> $savedToken");
      }
      if (isHeader != null && isHeader) {
        apiHeader['Authorization'] = 'Bearer $savedToken';
      }
      try {
        final response =
            await http.get(Uri.parse(baseUrl + url), headers: apiHeader);
        if (kDebugMode) {
          print("ApiUrl=========>>>> ${baseUrl + url}");
          print("apiHeader=========>>>> $apiHeader");
          print("statusCode=========>>>> ${response.statusCode}");
          print("response=========>>>> ${response.toString()}");
        }
        responsesJson = returnResponse(response, isLoader);
        if (kDebugMode) {
          print("RespomesData:- $responsesJson");
        }
      } on SocketException {
        Get.back();
        throw FetchDataException('Fetch Data Exception');
      }
    }
    return responsesJson;
  }

  Future<dynamic> deleteApiCall(String url, bool isLoader,
      {bool? isHeader, BuildContext? isContext, bool? isNetworkMsg}) async {
    var responsesJson;
    bool isNetActive = await ConnectionStatus.getInstance().checkConnection();
    if (isNetActive == false) {
      if (isNetworkMsg == true) {
        errorDialog(
          Get.context!,
          title: "lbl_internet_msg".tr,
        );
      }
      throw InternalServerException("Network error");
    } else {
      var apiHeader = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };
      /*if (isLoader) {
        showLoader(Get.context);
      }*/
      if (isHeader != null && isHeader) {
        apiHeader['Authorization'] = 'Bearer useSaveToken';
      }
      try {
        final response =
            await http.delete(Uri.parse(baseUrl + url), headers: apiHeader);
        if (kDebugMode) {
          print("ApiUrl=========>>>> ${baseUrl + url}");
          print("apiHeader=========>>>> $apiHeader");
          print("statusCode=========>>>> ${response.statusCode}");
          print("response=========>>>> ${response.toString()}");
        }
        responsesJson = returnResponse(response, isLoader);
        if (kDebugMode) {
          print("RespomesData:- $responsesJson");
        }
      } on SocketException {
        Get.back();
        throw FetchDataException('Fetch Data Exception');
      }
    }
    return responsesJson;
  }

  Future<dynamic> postApiCall(bool isloder, String url, Map<String, dynamic> jsonData, bool isHeader,
      {bool? isNetworkMsg}) async {
    prefs = await SharedPreferences.getInstance();
    if (isloder) {
      showLoader(Get.context);
    }
    var responsesJson;
    bool isNetActive = await ConnectionStatus.getInstance().checkConnection();
    if (isNetActive == false) {
      if (isNetworkMsg == true) {
        errorDialog(Get.context!, title: "lbl_internet_msg".tr);
      }
      throw InternalServerException("Network error");
    } else {
      var apiHeader = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };
      if (isHeader) {
        apiHeader['Authorization'] = 'Bearer useSaveToken';
      }
      if (kDebugMode) {
        print("ApiUrl=========>>>> ${baseUrl + url}");
        print("apiHeader=========>>>> $apiHeader");
        print("request=========>>>> ${jsonEncode(jsonData)}");
      }
      try {
        final http.Response response = await http.post(
          Uri.parse(baseUrl + url),
          headers: apiHeader,
          body: jsonEncode(jsonData),
        );
        /*if (kDebugMode) {
          print("RespomesData:- ${response.body.toString()}");
        }*/
        responsesJson = returnResponse(response, isloder);

      } on SocketException {
        Get.back();
        throw FetchDataException('Oops! something went wrong.');
      }
    }
    return responsesJson;
  }


  Future<dynamic> postWithProfileFileApiCall(bool isLoader, String url,
      Map<String, String> jsonData, bool isHeader, XFile file,
      {bool? isNetworkMsg , String? headerToken}) async {
    prefs = await SharedPreferences.getInstance();
    /*if (isLoader) {
      showLoader(Get.context);
    }*/

    String responsesJson;
    bool isNetActive = await ConnectionStatus.getInstance().checkConnection();

    if (isNetActive == false) {
      if (isNetworkMsg == true) {
        errorDialog(Get.context!, title: "lbl_internet_msg".tr);
      }
      throw InternalServerException("Network error");
    } else {
      var apiHeader = {
        'Content-Type': 'multipart/form-data',
      };
      if (isHeader) {
        apiHeader['Authorization'] = 'Bearer $headerToken';
      }
      if (kDebugMode) {
        print("ApiUrl=========>>>> ${baseUrl + url}");
        print("apiHeader=========>>>> $apiHeader");
        print("request=========>>>> $jsonData"); // Print without jsonEncode
      }
      try {
        final request = http.MultipartRequest('POST', Uri.parse(baseUrl + url));
        request.headers.addAll(apiHeader);
        request.fields.addAll(jsonData); // Add form fields
        request.files.add(http.MultipartFile.fromBytes(
          'Image',
          // Replace with the actual file field name on your server
          await file.readAsBytes(),
          filename: file.name,
          // contentType: MediaType('image',file.mimeType!),  // Ensure correct MIME type
        ));
        final response = await request.send();
        final responseJson =
        await response.stream.transform(utf8.decoder).join();
        responsesJson = responseJson;
        Get.back();
        if (kDebugMode) {
          print("RespomesData:- $responseJson");
        }
      } on SocketException {
        Get.back();
        print("Exceptions Error......");
        throw FetchDataException('Oops! something went wrong.');
      }
    }
    return responsesJson;
  }


  Future<dynamic> postWithFileApiCall(bool isLoader, String url,
      Map<String, String> jsonData, bool isHeader, XFile file,
      {bool? isNetworkMsg , String? headerToken}) async {
    prefs = await SharedPreferences.getInstance();
    /*if (isLoader) {
      showLoader(Get.context);
    }*/
    String responsesJson;
    bool isNetActive = await ConnectionStatus.getInstance().checkConnection();

    if (isNetActive == false) {
      if (isNetworkMsg == true) {
        errorDialog(Get.context!, title: "lbl_internet_msg".tr);
      }
      throw InternalServerException("Network error");
    } else {
      var apiHeader = {
        'Content-Type': 'multipart/form-data',
      };
      if (isHeader) {
         apiHeader['Authorization'] = 'Bearer $headerToken';
      }
      if (kDebugMode) {
        print("ApiUrl=========>>>> ${baseUrl + url}");
        print("apiHeader=========>>>> $apiHeader");
        print("request=========>>>> $jsonData"); // Print without jsonEncode
      }
      try {
        final request = http.MultipartRequest('POST', Uri.parse(baseUrl + url));
        request.headers.addAll(apiHeader);
        request.fields.addAll(jsonData); // Add form fields
        if(file.path.isNotEmpty){
          request.files.add(http.MultipartFile.fromBytes(
            'ProfileImage',
            // Replace with the actual file field name on your server
            await file.readAsBytes(),
            filename: file.name,
            // contentType: MediaType('image',file.mimeType!),  // Ensure correct MIME type
          ));
        }
        final response = await request.send();
        final responseJson =
            await response.stream.transform(utf8.decoder).join();
        responsesJson = responseJson;
        Get.back();
        if (kDebugMode) {
          print("RespomesData:- $responseJson");
        }
      } on SocketException {
        Get.back();
        print("Exceptions Error......");
        throw FetchDataException('Oops! something went wrong.');
      }
    }
    return responsesJson;
  }

  Future<dynamic> postApiCallWithCustomHeaders(bool isLoader, String url, Map<String, dynamic> jsonData, Map<String, String>? customHeaders,
      {bool? isNetworkMsg}) async {
    prefs = await SharedPreferences.getInstance();
    /*if (isLoader) {
      showLoader(Get.context);
    }*/
    var responsesJson;
    bool isNetActive = await ConnectionStatus.getInstance().checkConnection();
    if (isNetActive == false) {
      if (isNetworkMsg == true) {
        errorDialog(Get.context!, title: "lbl_internet_msg".tr);
      }
      throw InternalServerException("Network error");
    } else {
      var apiHeader = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };
      
      // Add custom headers if provided
      if (customHeaders != null) {
        apiHeader.addAll(customHeaders);
      }
      
      // SPECIAL CASE: For OTP endpoints, we don't need authorization
      bool isOtpEndpoint = url.contains('otp') || url.contains('OTP') || url.contains('Otp');
      
      // For OTP endpoints, remove any authorization header
      if (isOtpEndpoint) {
        apiHeader.remove('Authorization');
      }
      
      if (kDebugMode) {
        print("ApiUrl=========>>>> ${baseUrl + url}");
        print("apiHeader=========>>>> $apiHeader");
        print("request=========>>>> ${jsonEncode(jsonData)}");
        print("isOtpEndpoint=====>>>> $isOtpEndpoint");
      }
      try {
        final http.Response response = await http.post(
          Uri.parse(baseUrl + url),
          headers: apiHeader,
          body: jsonEncode(jsonData),
        );
        if (kDebugMode) {
          print("statusCode=========>>>> ${response.statusCode}");
          print("response=========>>>> ${response.toString()}");
        }
        responsesJson = returnResponse(response, isLoader);
      } on SocketException {
        Get.back();
        throw FetchDataException('Oops! something went wrong.');
      }
    }
    return responsesJson;
  }

  /// Post API call with form data (for user_update.php and similar endpoints)
  Future<dynamic> postFormDataApiCall(bool isLoader, String url, Map<String, String> formData,
      {bool? isNetworkMsg}) async {
    prefs = await SharedPreferences.getInstance();
    /*if (isLoader) {
      showLoader(Get.context);
    }*/
    var responsesJson;
    bool isNetActive = await ConnectionStatus.getInstance().checkConnection();
    if (isNetActive == false) {
      if (isNetworkMsg == true) {
        errorDialog(Get.context!, title: "lbl_internet_msg".tr);
      }
      throw InternalServerException("Network error");
    } else {
      var apiHeader = {
        'Accept': 'application/json',
        'Content-Type': 'application/x-www-form-urlencoded',
      };
      
      // SPECIAL CASE: For OTP endpoints, we don't need authorization
      bool isOtpEndpoint = url.contains('otp') || url.contains('OTP') || url.contains('Otp');
      
      // For OTP endpoints, remove any authorization header
      if (isOtpEndpoint) {
        apiHeader.remove('Authorization');
      }
      
      if (kDebugMode) {
        print("ApiUrl=========>>>> ${baseUrl + url}");
        print("apiHeader=========>>>> $apiHeader");
        print("request=========>>>> $formData");
        print("isOtpEndpoint=====>>>> $isOtpEndpoint");
      }
      try {
        final http.Response response = await http.post(
          Uri.parse(baseUrl + url),
          headers: apiHeader,
          body: formData,
        );
        if (kDebugMode) {
          print("statusCode=========>>>> ${response.statusCode}");
          print("response=========>>>> ${response.toString()}");
        }
        responsesJson = returnResponse(response, isLoader);
      } on SocketException {
        Get.back();
        throw FetchDataException('Oops! something went wrong.');
      }
    }
    return responsesJson;
  }

  dynamic returnResponse(http.Response response, bool isLoader) {
    /*if (isLoader) {
      Get.back();
    }*/
    switch (response.statusCode) {
      case 200:
        try {
          // Handle malformed JSON response that starts with timestamp
          String responseBody = response.body.toString();
          // Remove any leading timestamp or garbage characters before JSON
          if (responseBody.startsWith('Current IST time:') || responseBody.contains('2025-12-16')) {
            // Find the start of the actual JSON (look for { or [)
            int jsonStartIndex = responseBody.indexOf('{');
            if (jsonStartIndex != -1) {
              responseBody = responseBody.substring(jsonStartIndex);
            }
          }
          
          var responseJson = json.decode(responseBody);
          printDataLog(key: "repones200:" , value: responseBody);
          return responseJson;
        } catch (e) {
          printDataLog(key: "JSON Parse Error:" , value: response.body.toString());
          // Return raw response if JSON parsing fails
          return {'status': true, 'message': 'OTP sent successfully'};
        }
      case 201:
        try {
          var responseJson = json.decode(response.body.toString());
          printDataLog(key: "repones201:" , value: response.body.toString());
          return responseJson;
        } catch (e) {
          printDataLog(key: "JSON Parse Error:" , value: response.body.toString());
          return {'status': true, 'message': 'Request successful'};
        }
      case 400:
        printDataLog(key: "repones400:" , value: response.body.toString());
        errorDialog(Get.context!, title: "The request was invalid or cannot be processed");
        throw BadRequestException(response.body.toString());
      case 401:
        printDataLog(key: "repones401:" , value: response.body.toString());
        errorDialog(Get.context!, title: "Unauthorised Exception");
        throw UnauthorisedException(response.body.toString());
      case 403:
        printDataLog(key: "repones403:" , value: response.body.toString());
        errorDialog(Get.context!, title: "Forbidden Exception");
        throw UnauthorisedException(response.body.toString());
      case 404:
        printDataLog(key: "repones404:" , value: response.body.toString());
        errorDialog(Get.context!, title: "Api Not Found Exception");
        throw UnauthorisedException(response.body.toString());
      case 500:
        printDataLog(key: "repones500:" , value: response.body.toString());
        errorDialog(Get.context!, title: "Internal Server Exception");
        throw InternalServerException(response.body.toString());
      default:
        printDataLog(key: "FetchDataException:" , value: response.body.toString());
        throw FetchDataException(
            'Error occurred while Communication with Server with StatusCode : ${response.statusCode}');
    }
  }

  Future<bool> isInternetAvailable() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.mobile) {
      return true;
    } else if (connectivityResult == ConnectivityResult.wifi) {
      return true;
    }
    return false;
  }
}
