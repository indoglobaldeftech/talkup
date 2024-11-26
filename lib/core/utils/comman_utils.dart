import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import '../../app_export.dart';
import '../network/connectivity.dart';
import 'comman_model.dart';
import 'text_style.dart';

bool validatePassword(String password) {
  final regex = RegExp(r'^(?=.*[A-Z])(?=.*[\W_])+(?=.*\S).{6,}$');
  return regex.hasMatch(password) &&
      password.length <= 20; // Optional maximum length check
}

bool isValidEmail(String email) {
  final regex = RegExp(
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$');
  return regex.hasMatch(email);
}

showSnackBar(title, message) {
  return Get.snackbar(
    title,
    message,
    backgroundColor: whiteColor,
    snackPosition: SnackPosition.BOTTOM,
    overlayColor: Colors.transparent,
    overlayBlur: 0.1,
    margin: EdgeInsets.symmetric(horizontal: 20.h, vertical: 10.h),
  );
}

showSnackBarCustom(title, message) {
  return Get.snackbar(
    title,
    message,
    titleText: Text(title, style: CustomTextStyle().normalText),
    messageText: Text(message, style: CustomTextStyle().normalText),
    backgroundColor: whiteColor,
    snackPosition: SnackPosition.BOTTOM,
    overlayColor: Colors.transparent,
    overlayBlur: 0.1,
    margin: EdgeInsets.symmetric(horizontal: 20.h, vertical: 10.h),
  );
}

String generateMd5(String input) {
  final bytes = utf8.encode(input);
  final digest = md5.convert(bytes);
  return digest.toString();
}

String computeHashString({first, second}) {
  final cryStr = first + second;
  if (kDebugMode) {
    print("ComputeHash:- $first $second");
  }
  return computeHash(cryStr);
}

String computeHash(String input) {
  if (kDebugMode) {
    print("HashString:-- $input");
  }
  final bytes = utf8.encode(input); // Encode as UTF-8 bytes
  final digest = md5.convert(bytes); // Apply MD5 hash
  // Format hash as lowercase hexadecimal string:
  final hashString = digest.toString().toLowerCase();
  return hashString;
}

bool compareTimestampWithCurrent(String dateTimeString) {
  print("Date-- $dateTimeString");
  try {
    String cleanedString =
        dateTimeString.substring(1, dateTimeString.length - 1).trim();
    print("Date-- $cleanedString");
    DateTime? parsedDateTime =
        DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSSSSSZ").parse(cleanedString);
    // Get timestamps in milliseconds
    int parsedTimestamp = parsedDateTime.millisecondsSinceEpoch;
    int currentTimestamp = DateTime.now().millisecondsSinceEpoch;
    // Compare timestamps and return appropriate message
    if (kDebugMode) {
      print(
          "parsedTime:- $parsedTimestamp currentTimestamp:- $currentTimestamp");
    }
    if (parsedTimestamp > currentTimestamp) {
      return true;
    } else if (parsedTimestamp < currentTimestamp) {
      return false;
    } else {
      return false;
    }
  } catch (e) {
    print("ERROR-- $e");
    return false;
  }
}

String getDateTime(String date, String format) {
  if (date.contains("T")) {
    date = date.split("T")[0];
  }
  DateTime dateTime = DateTime.parse(date);
  String formattedDate = DateFormat(format).format(dateTime);
  return formattedDate;
}

String getDateTimeUsingTFormat(String date, String format) {
  DateTime dateTime = DateTime.parse(date);
  String formattedDate = DateFormat(format).format(dateTime);
  return formattedDate;
}

String getStringDateFormatted({String? date, String? formatted}) {
  DateTime dateTime = DateTime.parse(date!);
  String formattedDate = DateFormat(formatted!).format(dateTime);
  return formattedDate;
}

void printDataLog({String? key, String? value}) {
  if (kDebugMode) {
    print("$key ===> $value");
  }
}

String getDateTimeString(String? timeString) {
  DateTime parsedTime = DateTime.parse(timeString!);
  String formattedTime =
      DateFormat('E, d MMM yyyy \'at\' h:mm a').format(parsedTime);
  return formattedTime;
}

Widget noRecordFound() {
  return Center(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Lottie.asset('assets/lottie/no_data.json',
            repeat: true, fit: BoxFit.fill, height: 100, width: 100),
        Text("lbl_msg_no_record_found".tr)
      ],
    ),
  );
}

String getGreeting() {
  var hour = DateTime.now().hour;
  if (hour >= 0 && hour < 12) {
    return 'Good Morning';
  } else if (hour >= 12 && hour < 17) {
    return 'Good Afternoon';
  } else {
    return 'Good Evening';
  }
}

Widget comingSoon() {
  return const Center(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.all(8.0),
          child: Text("This Page will be integrated with the Utility.",
              textAlign: TextAlign.center,
              style: TextStyle(color: textFieldColor, fontSize: 16)),
        )
      ],
    ),
  );
}

Future<LocationModel> getLocation() async {
  bool serviceEnabled;
  LocationPermission permission;
  LocationModel model = LocationModel();
  //Check if location services are enabled
  serviceEnabled = await Geolocator.isLocationServiceEnabled();

  if (!serviceEnabled) {
    return model;
  }
  //Check location permission
  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return model;
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return model;
  }

  // Get the current location
  Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high);
  // locationMessage.value = 'Latitude: ${position.latitude}, Longitude: ${position.longitude}';
  // Get Address from Lat/Long
  List<Placemark> placemarks =
      await placemarkFromCoordinates(position.latitude, position.longitude);
  Placemark place = placemarks[0];
  model = LocationModel(
      name: place.street,
      country: place.country,
      lat: position.latitude,
      long: position.longitude,
      state: place.administrativeArea,
      locality: place.locality,
  );
  return model;
}

String formatDate(String dateString) {
  // Parse the input date string
  DateTime dateTime = DateTime.parse(dateString);

  // Format the date as "01 July 2024"
  String formattedDate = DateFormat('dd MMMM yyyy').format(dateTime);

  return formattedDate;
}

String formatDateMMDDYYY(String dateString) {
  // Parse the input date string
  DateTime dateTime = DateTime.parse(dateString);

  // Format the date as "01 July 2024"
  String formattedDate = DateFormat('MM-dd-yyyy').format(dateTime);

  return formattedDate;
}

Future<XFile?> base64ToXFile(String base64String) async {
  try {
    // Step 1: Decode the Base64 string into bytes
    Uint8List bytes = base64Decode(base64String);

    // Step 2: Get the temporary directory of the device
    final tempDir = await getTemporaryDirectory();

    // Step 3: Create a temporary file in that directory
    File file = File('${tempDir.path}/temp_image.png');

    // Step 4: Write the bytes to the file
    await file.writeAsBytes(bytes);
    // Step 5: Convert the file to XFile
    XFile xFile = XFile(file.path);
    return xFile;
  } catch (e) {
    print("Error converting base64 string to XFile: $e");
    return null;
  }
}
