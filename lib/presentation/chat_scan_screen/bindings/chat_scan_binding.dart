import 'package:get/get.dart';
import '../controllers/chat_scan_controller.dart';

class ChatScanBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChatScanController>(() => ChatScanController());
  }
}
