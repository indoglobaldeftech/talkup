import '../../../app_export.dart';

class SplashController extends GetxController {
  final prefs = Get.find<PrefUtils>();
  @override
  void onReady() {
    Future.delayed(const Duration(milliseconds: 2000), () {
      if(prefs.getBool(hasSeenIntro) != null && prefs.getBool(hasSeenIntro)! ){
        Get.toNamed(
          AppRoutes.loginScreen, // use dashborad screen
        );
      }else{
        Get.toNamed(
          AppRoutes.introScreen, // use dashborad screen
        );
      }
    });
  }
}
