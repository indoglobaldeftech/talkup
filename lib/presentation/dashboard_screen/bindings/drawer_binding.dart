import 'package:get/get.dart';
import 'package:talkup/presentation/chat_screen/controllers/chat_controller.dart';
import '../controllers/drawer_controller.dart';
class DrawerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DrawerCustomController>(() => DrawerCustomController());
    Get.lazyPut<ChatController>(() => ChatController());
  }
}
