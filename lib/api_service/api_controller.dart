import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../api_service/api_base_helper.dart';
import 'api_config.dart';


class ApiController {

  /*Future<dynamic> preRegister({@required body}) async {
    var url = "$preRegisterUrl?customerIdentity=$body";
    var responsesData =
        await ApiBaseHelper().getApiCall(url, true, isNetworkMsg: true);
    return responsesData;
  }
  Future<dynamic> token({@required body}) async {
    var url = "$tokenUrl?customerIdentity=$body";
    var responsesData =
        await ApiBaseHelper().getApiCall(url, true, isNetworkMsg: true);
    print("RESPONESDATA- ${responsesData.toString()}");
    return responsesData;
  }

  Future<dynamic> register({@required body}) async {
    var responsesData = await ApiBaseHelper()
        .postApiCall(true, registerUrl, body, false, isNetworkMsg: true);
    return responsesData;
  }

  Future<dynamic> login({@required body}) async {
    var responsesData = await ApiBaseHelper()
        .postApiCall(true, loginUrl, body, false, isNetworkMsg: true);
    return responsesData;
  }

  Future<dynamic> getNotificationList({bool? isFilter, String? filterValue,String? tokenValue}) async {
    String? url;
    if (isFilter! == true) {
      url = "$notificationUrl?filter=$filterValue";
    } else {
      url = notificationUrl;
    }
    var responsesData = await ApiBaseHelper().getApiCall(url,  true, isNetworkMsg: true, isHeader: true, savedToken: tokenValue);
    return responsesData;
  }

  Future<dynamic> getPaymentHistory(
      {bool? isFilter, String? filterValue,String? tokenValue}) async {
    String? url;
    if (isFilter! == true) {
      url = "$paymentHistoryUrl?filter=$filterValue";
    } else {
      url = paymentHistoryUrl;
    }
    var responsesData =
        await ApiBaseHelper().getApiCall(url, true, isNetworkMsg: true, isHeader: true, savedToken: tokenValue);
    print(responsesData);
    return responsesData;
  }

  Future<dynamic> getExclusiveDeals(String? tokenValue) async {
    var responsesData = await ApiBaseHelper().getApiCall(
        exclusiveDealsUrl, true,
        isNetworkMsg: true, isHeader: true, savedToken: tokenValue);
    return responsesData;
  }

  Future<dynamic> getShopList({bool? isFilter, String? filterValue, String? apiToken}) async {
    String? url;
    if (isFilter! == true) {
      url = "$shopUrl?filter=$filterValue";
    } else {
      url = shopUrl;
    }
    var responsesData = await ApiBaseHelper().getApiCall(url, true, isNetworkMsg: true, isHeader: true, savedToken: apiToken);
    return responsesData;
  }

  Future<dynamic> getProfile(String? tokenValue) async {
    var responsesData = await ApiBaseHelper().getApiCall(profileUrl, true, isNetworkMsg: true, isHeader: true, savedToken: tokenValue);
    return responsesData;
  }

  Future<dynamic> profileUpdate({@required body, XFile? file, String? headerToken}) async {
    return await ApiBaseHelper().postWithFileApiCall(true, updateProfile, body, true, file!, isNetworkMsg: true, headerToken: headerToken);
  }

  Future<dynamic> getCalculatePayment(String? tokenValue , String? amount,String? userId) async {
    String? url = "$calculatePayment/$userId?paymentAmount=$amount";
    var responsesData = await ApiBaseHelper().getApiCall(url, true, isNetworkMsg: true, isHeader: true, savedToken: tokenValue);
    return responsesData;
  }*/

}
