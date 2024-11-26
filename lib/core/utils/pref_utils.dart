import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'comman_model.dart';
class PrefUtils {
  static SharedPreferences? _sharedPreferences;

  PrefUtils() {
    SharedPreferences.getInstance().then((value) {
      _sharedPreferences = value;
    });
  }

  Future<void> init() async {
    _sharedPreferences ??= await SharedPreferences.getInstance();
  }

  ///will clear all the data stored in preference
  void clearPreferencesData() async {
    _sharedPreferences!.clear();
  }


 Future<String?> getString(String key) async {
    var storage =  const FlutterSecureStorage();
    return await storage.read(key: key);
  }

  Future<void> setValue(String key,dynamic value) async {
    var storage =  const FlutterSecureStorage();
    return await storage.write(key: key, value: value);
  }


  bool? getBool(String key) {
    return _sharedPreferences!.getBool(key);
  }

  Future<void> putBool(String key, bool value) {
    return _sharedPreferences!.setBool(key, value);
  }

  Future<bool> clear() async {
    var storage  =  const FlutterSecureStorage();
    await storage.deleteAll();
    return _sharedPreferences!.clear();
  }




  void saveLocationDetails(LocationModel model) async {
    String userJson = jsonEncode(model.toJson());
    var storage =  const FlutterSecureStorage();
    await storage.write(key: "location_details", value: userJson);
  }

  Future<LocationModel?> getLocationDetails() async {
    var storage=  const FlutterSecureStorage();
    String? userJson = await storage.read(key: "location_details");
    if (userJson != null) {
      return LocationModel.fromJson(jsonDecode(userJson));
    } else {
      return LocationModel();
    }
  }

  static Future<void> saveMeterList(List<String> list) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('meter_list', list);
  }

  static   Future<List<String>> getMeterList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? list = prefs.getStringList('meter_list');
    return list ?? []; // Return an empty list if no value is found
  }

}
