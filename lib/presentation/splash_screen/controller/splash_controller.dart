import '../../../app_export.dart';
import '../../auth_screen/services/firebase_auth_service.dart';
class SplashController extends GetxController {
  final prefs = Get.find<PrefUtils>();
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  @override
  void onReady() {
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (_authService.isSignedIn) {
        Get.toNamed(
          AppRoutes.mainScreen, // use login screen
        );
      } else {
        Get.toNamed(
          AppRoutes.loginScreen, // use intro screen
        );
      }
    });
  }
}
