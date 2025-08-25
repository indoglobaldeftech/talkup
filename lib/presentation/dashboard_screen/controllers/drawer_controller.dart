import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DrawerCustomController extends GetxController {
  // Define selectedIndex as a reactive variable
  final RxInt selectedIndex = 0.obs;

  // User information
  final RxString userName = 'John Doe'.obs;
  final RxString userMobile = '+91 9876543210'.obs;
  final RxString userImage = ''.obs;

  // Menu items
  final List<Map<String, dynamic>> menuItems = [
    {'title': 'Home', 'icon': Icons.home, 'route': '/home'},
    {'title': 'Chat History', 'icon': Icons.chat_bubble_outline, 'route': '/chat-history'},
    {'title': 'Translate', 'icon': Icons.translate, 'route': '/translate'},
    {'title': 'Voice Settings', 'icon': Icons.mic_outlined, 'route': '/voice-settings'},
    {'title': 'Language Settings', 'icon': Icons.language, 'route': '/language-settings'},
    {'title': 'Profile', 'icon': Icons.person_outline, 'route': '/profile'},
    {'title': 'Subscription', 'icon': Icons.star_outline, 'route': '/subscription'},
    {'title': 'Help & Support', 'icon': Icons.help_outline, 'route': '/help'},
    {'title': 'Settings', 'icon': Icons.settings_outlined, 'route': '/settings'},
    {'title': 'Logout', 'icon': Icons.logout, 'route': '/logout'},
  ];

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  void _loadUserData() {
    // Load user data from storage or API
    userName.value = 'John Doe';
    userMobile.value = '+91 9876543210';
    userImage.value = 'https://randomuser.me/api/portraits/men/1.jpg';
  }

  // Method to select menu item
  void selectMenuItem(int index) {
    selectedIndex.value = index; // Update the reactive variable
    final selectedItem = menuItems[index];

    // Close drawer
    Get.back();

    // Handle navigation
    _handleNavigation(selectedItem['route']);

    // Show feedback
    Get.snackbar(
      'Navigation',
      'Selected: ${selectedItem['title']}',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
      backgroundColor: Colors.blue.withOpacity(0.8),
      colorText: Colors.white,
    );
  }

  void _handleNavigation(String route) {
    switch (route) {
      case '/home':
        Get.offAllNamed('/home');
        break;
      case '/chat-history':
        Get.toNamed('/chat-history');
        break;
      case '/translate':
        Get.toNamed('/translate');
        break;
      case '/voice-settings':
        Get.toNamed('/voice-settings');
        break;
      case '/language-settings':
        Get.toNamed('/language-settings');
        break;
      case '/profile':
        Get.toNamed('/profile');
        break;
      case '/subscription':
        Get.toNamed('/subscription');
        break;
      case '/help':
        Get.toNamed('/help');
        break;
      case '/settings':
        Get.toNamed('/settings');
        break;
      case '/logout':
        _handleLogout();
        break;
    }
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
