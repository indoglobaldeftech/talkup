import 'package:get/get.dart';
import 'package:talkup/presentation/chat_screen/controllers/chat_controller.dart';
import '../../add_minutes_screen/controllers/payment_controller.dart';
import '../../chat_scan_screen/controllers/chat_scan_controller.dart';
import '../../setting/controllers/voice_setting_controller.dart';
import '../controllers/drawer_controller.dart';
class DrawerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DrawerCustomController>(() => DrawerCustomController());
    Get.lazyPut<ChatController>(() => ChatController());
    Get.lazyPut<ChatScanController>(() => ChatScanController());
    Get.lazyPut<PaymentController>(() => PaymentController());
    Get.lazyPut<VoiceSettingController>(() => VoiceSettingController());
  }
}
