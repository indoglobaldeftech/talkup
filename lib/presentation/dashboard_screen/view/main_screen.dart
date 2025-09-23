import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:talkup/presentation/chat_scan_screen/view/chat_scan_screen.dart';
import 'package:talkup/presentation/chat_screen/view/chat_screen.dart';
import 'package:talkup/presentation/setting/view/voice_setting_screen.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/image_constant.dart';
import '../../../widgets/custom_image_view.dart';
import '../../acadamy/view/acadamy_screen.dart';
import '../../add_minutes_screen/view/payment_screen.dart';
import '../controllers/drawer_controller.dart';
import 'custom_drawer.dart';

class MainScreen extends GetWidget<DrawerCustomController> {
  MainScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
      drawer: const CustomDrawer(),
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
            IconButton(
              icon: const Icon(
                Icons.notifications_none,
                color: blueColorDark,
                size: 28,
              ),
              onPressed: () => {},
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
        return const ChatScreen();
      case 1:
        return const ChatScanScreen();
      case 9:
        return const PaymentScreen();
      case 3:
        return const VoiceSettingScreen();
      default:
        return const ChatScreen();
    }
  }

  static void showSimpleLogout() {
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
            onPressed: () {
              Get.back(); // Close dialog
              //_performLogout();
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
}
