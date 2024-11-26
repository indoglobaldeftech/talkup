import '../../../app_export.dart';
class SplashController extends GetxController {
  final prefs = Get.find<PrefUtils>();
  @override
  void onReady() {
    Future.delayed(const Duration(milliseconds: 2000), () {

      /*if(prefs.getBool(isLogin) != null && prefs.getBool(isLogin)! ){
        Get.toNamed(
          AppRoutes.dashBoardScreen, // use dashborad screen
        );
      }else{
        Get.toNamed(
          AppRoutes.loginScreen, // use dashborad screen
        );
      }*/
    });

  }






}
