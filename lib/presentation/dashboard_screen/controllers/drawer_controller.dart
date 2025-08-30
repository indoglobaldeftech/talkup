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
    {'title': 'Home', 'icon': Icons.home_outlined, 'route': '/home'},
    {'title': 'Scan Image', 'icon': Icons.chat_bubble_outline, 'route': '/chat-history'},
    {'title': 'Add Minutes', 'icon': Icons.translate, 'route': '/translate'},
    {'title': 'Voice Settings', 'icon': Icons.mic_outlined, 'route': '/voice-settings'},
    {'title': 'Profile', 'icon': Icons.person_outline, 'route': '/profile'},
    {'title': 'Subscription', 'icon': Icons.star_outline, 'route': '/subscription'},
    {'title': 'Help & Support', 'icon': Icons.help_outline, 'route': '/help'},
    {'title': 'Privacy Policy', 'icon': Icons.privacy_tip_outlined, 'route': '/help'},
    {'title': 'Settings', 'icon': Icons.settings_outlined, 'route': '/settings'},
    {'title': 'Logout', 'icon': Icons.logout, 'route': '/logout'},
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
