import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:talkup/app_export.dart';

import '../../auth_screen/services/firebase_auth_service.dart';

class DrawerCustomController extends GetxController {
  // Define selectedIndex as a reactive variable
  final RxInt selectedIndex = 0.obs;
  final FirebaseAuthService authService = Get.find<FirebaseAuthService>();
  final prefs = Get.find<PrefUtils>();
  // User information
  final RxString userName = 'John Doe'.obs;
  final RxString userMobile = '+91 9876543210'.obs;
  final RxString userImage = ''.obs;

  // Menu items
  final List<Map<String, dynamic>> menuItems = [
    {'title': 'Talk Now', 'icon': Icons.mic_none_outlined, 'route': '/home'},
    {'title': 'Image Translate', 'icon': Icons.chat_bubble_outline, 'route': '/chat-history'},
    {'title': 'Academy', 'icon': Icons.history_edu, 'route': '/academy'},
    {'title': 'About us', 'icon': Icons.info_outline, 'route': '/home'},
    {'title': 'Terms Condition', 'icon': Icons.person_outline, 'route': '/home'},
    {'title': 'Privacy', 'icon': Icons.privacy_tip_outlined, 'route': '/home'},
    {'title': 'Disclamour', 'icon': Icons.disabled_by_default_outlined, 'route': '/home'},
    {'title': 'Help', 'icon': Icons.help_outline, 'route': '/help'},
    {'title': 'My Account', 'icon': Icons.person, 'route': '/help'},
    {'title': 'Add Minutes', 'icon': Icons.translate, 'route': '/translate'},
    {'title': 'Log out', 'icon': Icons.logout, 'route': '/logout'},
  ];

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }
  void _loadUserData() async {
    // Load user data from storage or API
    var userID  = await prefs.getString(uuid);
    authService.getUser(userID!).then((userData) {
      var userDisplayName = "User Name";
      print("UserName--- ${userData!.displayName.toString()}");
      if(userData!.displayName.toString() != "null"){
        userDisplayName = userData.displayName!;
      }
      userName.value = userDisplayName;
      userMobile.value = userData!.phoneNumber ?? "";
    },);
    userImage.value = 'https://randomuser.me/api/portraits/lego/5.jpg';
  }

  // Method to select menu item
  void selectMenuItem(int index) {
    selectedIndex.value = index; // Update the reactive variable
    final selectedItem = menuItems[index];
    // Close drawer
    Get.back();
  }



  void editProfile() {
    Get.back();
    Get.toNamed('/profile');
  }

  void _handleLogout() {
    Get.defaultDialog(
      title: 'Logout',
      middleText: 'Are you sure you want to logout?',
      textConfirm: 'Yes',
      textCancel: 'No',
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        Get.offAllNamed('/login');
      },
    );
  }

  void updateUserInfo({String? name, String? mobile, String? imageUrl}) {
    if (name != null) userName.value = name;
    if (mobile != null) userMobile.value = mobile;
    if (imageUrl != null) userImage.value = imageUrl;
  }
}
