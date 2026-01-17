import 'package:get/get.dart';
import 'package:talkup/presentation/chat_screen/controllers/chat_controller.dart';
import '../../add_minutes_screen/controllers/payment_controller.dart';
import '../../chat_scan_screen/controllers/chat_scan_controller.dart';
import '../../setting/controllers/voice_setting_controller.dart';
import '../../auth_screen/services/firebase_auth_service.dart';
import '../../auth_screen/services/firestore_service.dart';
import '../controllers/drawer_controller.dart';
class DrawerBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure Firebase services are available
    if (!Get.isRegistered<FirebaseAuthService>()) {
      Get.put<FirebaseAuthService>(FirebaseAuthService());
    }
    if (!Get.isRegistered<FirestoreService>()) {
      Get.put<FirestoreService>(FirestoreService());
    }

    Get.lazyPut<DrawerCustomController>(() => DrawerCustomController());
    Get.lazyPut<ChatController>(() => ChatController());
    Get.lazyPut<ChatScanController>(() => ChatScanController());
    Get.lazyPut<PaymentController>(() => PaymentController());
    Get.lazyPut<VoiceSettingController>(() => VoiceSettingController());
  }
}
