import '../../../app_export.dart';
import '../../auth_screen/services/firebase_auth_service.dart';

class SplashController extends GetxController {
  final prefs = Get.find<PrefUtils>();
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();
  
  @override
  void onReady() {
    Future.delayed(const Duration(milliseconds: 2000), () async {
      // Check if user ID exists in local storage
      String? userId = await prefs.getString('user_id');
      
      if (userId != null && userId.isNotEmpty) {
        // User ID exists, navigate to main screen
        Get.toNamed(
          AppRoutes.mainScreen,
        );
      } else if (_authService.isSignedIn) {
        Get.toNamed(
          AppRoutes.mainScreen,
        );
      } else {
        Get.toNamed(
          AppRoutes.loginScreen,
        );
      }
    });
  }
}