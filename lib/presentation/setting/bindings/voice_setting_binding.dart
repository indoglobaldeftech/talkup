import 'package:get/get.dart';
import 'package:talkup/presentation/setting/controllers/voice_setting_controller.dart';
class VoiceSettingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VoiceSettingController>(() => VoiceSettingController());
  }
}
