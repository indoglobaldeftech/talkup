import 'package:firebase_core/firebase_core.dart';
import 'package:talkup/presentation/auth_screen/services/firebase_auth_service.dart';
import 'package:talkup/presentation/auth_screen/services/firestore_service.dart';

import 'app_export.dart';
import 'app_themes.dart';
import 'core/utils/initial_bindings.dart';
import 'localization/app_localization.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp();
  // Register dependencies
  _initializeDependencies();
  runApp(const MyApp());
}

// Initialize all dependencies
void _initializeDependencies() {
  // Register FirestoreService first
  Get.put<FirestoreService>(FirestoreService(), permanent: true);

  // Register FirebaseAuthService (depends on FirestoreService)
  Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);

}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, deviceType) {
        return GetMaterialApp(
          title: 'Fotato Driver',
          color: whiteColor,
          debugShowCheckedModeBanner: false,
          initialRoute: AppRoutes.splashScreen,
          initialBinding: InitialBindings(),
          getPages: AppRoutes.pages,
          translations: AppLocalization(),
          locale: Get.deviceLocale,
          theme: CustomTheme.lightTheme,
          darkTheme: CustomTheme.lightTheme,
          themeMode: ThemeMode.system,
        );
      },
    );
  }
}
