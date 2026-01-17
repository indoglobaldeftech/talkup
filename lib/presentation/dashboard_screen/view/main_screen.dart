import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:talkup/presentation/chat_scan_screen/view/chat_scan_screen.dart';
import 'package:talkup/presentation/chat_screen/view/chat_screen.dart';
import 'package:talkup/presentation/setting/view/voice_setting_screen.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/image_constant.dart';
import '../../../widgets/custom_image_view.dart';
import '../../add_minutes_screen/view/payment_screen.dart';
import '../controllers/drawer_controller.dart';
import 'custom_drawer.dart';
import '../../auth_screen/services/firebase_auth_service.dart';
import '../../../routes/app_routes.dart';
import '../../../api_service/api_controller.dart';

class MainScreen extends GetWidget<DrawerCustomController> {
  MainScreen({super.key});
  
  // Use nullable FirebaseAuthService and lazy initialization
  FirebaseAuthService? _authService;
  
  // Getter to access auth service with lazy initialization
  FirebaseAuthService get authService {
    if (_authService == null) {
      try {
        _authService = Get.find<FirebaseAuthService>();
      } catch (e) {
        print('⚠️ FirebaseAuthService not found: $e');
        _authService = FirebaseAuthService();
        Get.put(_authService!);
      }
    }
    return _authService!;
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
      drawer: const CustomDrawer(),
      endDrawer: _buildAccountDrawer(context),
      body: Obx(() => _getSelectedScreen(controller.selectedIndex.value)), // ✅ Now works
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      leading: Builder(
        builder: (BuildContext context) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87),
          onPressed: () => Scaffold.of(context).openDrawer(), // Now works correctly
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomImageView(
            width: 100,
            imagePath: ImageConstant.imgLogo,
          ),
        ],
      ),
      actions: [
        Stack(
          children: [
            Builder(
              builder: (BuildContext context) => IconButton(
                icon: const Icon(
                  // Icons.notifications_none,
                  Icons.account_circle,
                  color: blueColorDark,
                  size: 28,
                ),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: const Text(
                  '1',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _getSelectedScreen(int index) {
    switch (index) {
      case 0:
        /// Main chat interface for text conversations with AI
        return const ChatScreen();
      case 1:
        /// QR code scanner for quick chat connections
        return const ChatScanScreen();
      case 9:
        /// Payment screen for purchasing talk minutes/credits
        return const PaymentScreen();
      case 3:
        /// Voice settings and audio configuration screen
        return const VoiceSettingScreen();
      default:
        /// Default fallback - returns to main chat screen
        return const ChatScreen();
    }
  }

  static void showSimpleLogout() async {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // Close dialog
              // Get current user data
              final authService = Get.find<FirebaseAuthService>();
              final user = authService.currentUser.value;
              if (user != null) {
                try {
                  // Get device information
                  final apiController = Get.find<ApiController>();
                  final deviceInfo = await apiController.getDeviceInfo();
                  
                  // Call logout API
                  await apiController.logout(
                    mobile: user.phoneNumber,
                    deviceId: deviceInfo['deviceId'] ?? 'unknown',
                  );
                } catch (e) {
                  print('Error calling logout API: $e');
                  // Continue with local logout even if API fails
                }
              }
              
              // Perform local logout
              await authService.signOut();
              Get.offAllNamed(AppRoutes.loginScreen);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
  Widget _buildChatHistoryScreen() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 80, color: Colors.blue),
          SizedBox(height: 16),
          Text(
            'Chat History Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
  Widget _buildTranslateScreen() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.translate, size: 80, color: Colors.blue),
          SizedBox(height: 16),
          Text(
            'Translate Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
  Widget _buildAccountDrawer(BuildContext context) {
    // Refresh user data when drawer is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      authService.refreshUserData();
    });
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final drawerWidth = screenWidth * 0.75;
    final headerHeight = screenHeight * 0.16; // Reduced from 0.21 to 0.16
    return SizedBox(
      width: drawerWidth,
      child: Drawer(
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              Container(
                height: headerHeight,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: grayLightExtraColor,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 12), // left padding added
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start, // align text to left
                    children: [
                      const SizedBox(height: 8),
                      // Display user name
                      Obx(() {
                        String displayName = 'Guest'; // Default
                        if (authService.currentUser.value?.displayName?.isNotEmpty == true) {
                          displayName = authService.currentUser.value!.displayName!;
                        }

                        return Text(
                          // 'Logged as $displayName',
                          'Logged as',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }),
                      const SizedBox(height: 2),
                      // Display mobile number
                      Obx(() {
                        String phoneNumber = authService.currentUser.value?.phoneNumber ?? '';
                        if (phoneNumber.isEmpty) {
                          return Text(
                            'No phone number',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800, // Bold text
                            ),
                          );
                        }
                        
                        // Format phone number if needed
                        String formattedNumber = phoneNumber.trim();
                        
                        // Add country code if missing and number is 10 digits (Indian format)
                        if (!formattedNumber.startsWith('+')) {
                          // Check if it looks like an Indian number (10 digits)
                          String digitsOnly = formattedNumber.replaceAll(RegExp(r'\D'), '');
                          if (digitsOnly.length == 10) {
                            formattedNumber = '+91$formattedNumber';
                          } else if (digitsOnly.length == 12 && digitsOnly.startsWith('91')) {
                            // If it's 12 digits starting with 91, add + at the beginning
                            formattedNumber = '+$digitsOnly';
                          } else if (digitsOnly.length == 11 && digitsOnly.startsWith('0')) {
                            // If it starts with 0, it might be a local format
                            formattedNumber = '+91${digitsOnly.substring(1)}';
                          }
                        }
                        
                        return Text(
                          formattedNumber,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800, // Bold text
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              // Menu items
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      dense: true, // Reduce line spacing
                      leading: const Icon(Icons.person_outline, color: blueColorDark),
                      title: const Text('My Profile'),
                      onTap: () {
                        Get.back();
                        /// Navigate to user profile management screen
                        Get.toNamed(AppRoutes.profileScreen);
                      },
                    ),
                    ListTile(
                      dense: true, // Reduce line spacing
                      leading: const Icon(Icons.payment_outlined, color: blueColorDark),
                      title: const Text('My Payments'),
                      onTap: () {
                        Get.back();
                        /// Navigate to payment history and billing management screen
                        Get.toNamed('/my_payments');
                      },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.notifications_outlined, color: blueColorDark),
                      title: const Text('Notifications'),
                      onTap: () {
                        Get.back();
                        /// Navigate to notification settings and history screen
                        Get.toNamed('/notification');
                      },
                    ),
                  
                    ListTile(
                      dense: true, // Reduce line spacing
                      leading: const Icon(Icons.info_outline, color: blueColorDark),
                      title: const Text('About Us'),
                      onTap: () {
                        Get.back();
                        // Navigate to About Us screen
                        Get.toNamed('/about_us');
                      },
                    ),
                    ListTile(
                      dense: true, // Reduce line spacing
                      leading: const Icon(Icons.person_outline, color: blueColorDark),
                      title: const Text('Terms & Conditions'),
                      onTap: () {
                        Get.back();
                        // Navigate to Terms & Conditions screen
                        Get.toNamed('/terms_and_conditions');
                      },
                    ),
                    ListTile(
                      dense: true, // Reduce line spacing
                      leading: const Icon(Icons.privacy_tip_outlined, color: blueColorDark),
                      title: const Text('Privacy'),
                      onTap: () {
                        Get.back();
                        // Navigate to Privacy screen
                        Get.toNamed('/privacy_policy');
                      },
                    ),
                    ListTile(
                      dense: true, // Reduce line spacing
                      leading: const Icon(Icons.disabled_by_default_outlined, color: blueColorDark),
                      title: const Text('Disclaimer'),
                      onTap: () {
                        Get.back();
                        // Navigate to Disclaimer screen
                        Get.toNamed('/disclaimer');
                      },
                    ),
                    const Divider(),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text(
                        'Logout',
                        style: TextStyle(color: Colors.red),
                      ),
                      onTap: () {
                        Get.back();
                        /// Show logout confirmation dialog and handle user session termination
                        showSimpleLogout();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
