import '../../../app_export.dart';

class SplashController extends GetxController {
  final prefs = Get.find<PrefUtils>();
  @override
  void onReady() {
    Future.delayed(const Duration(milliseconds: 2000), () {
      /* if(prefs.getBool(hasSeenIntro) != null && prefs.getBool(hasSeenIntro)! ){
        Get.toNamed(
          AppRoutes.introScreen, // use login screen
        );
      }else{
        Get.toNamed(
          AppRoutes.introScreen, // use intro screen
        );
      } */
      Get.toNamed(
        AppRoutes.loginScreen, // use intro screen
      );
    });
  }
}
