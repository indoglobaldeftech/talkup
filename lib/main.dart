import 'package:firebase_core/firebase_core.dart';
import 'package:talkup/presentation/auth_screen/services/firebase_auth_service.dart';
import 'package:talkup/presentation/auth_screen/services/firestore_service.dart';
import 'app_export.dart';
import 'app_themes.dart';
import 'core/utils/initial_bindings.dart';
import 'localization/app_localization.dart';
import 'api_service/api_controller.dart';
import 'core/utils/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp();
  // Initialize notification service
  await NotificationService.initialize();
  // Check for initial notification when app starts
  await NotificationService.checkForInitialNotification();
  // Register dependencies
  _initializeDependencies();
  runApp(const MyApp());
}

// Initialize all dependencies
void _initializeDependencies() {
  // Register ApiController first
  Get.put<ApiController>(ApiController(), permanent: true);
  // Register FirestoreService first
  Get.put<FirestoreService>(FirestoreService(), permanent: true);
  // Register FirebaseAuthService (depends on FirestoreService and ApiController)
  Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, deviceType) {
        return GetMaterialApp(
          title: 'talkup',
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
