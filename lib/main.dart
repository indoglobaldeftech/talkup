import 'app_export.dart';
import 'app_themes.dart';
import 'core/utils/initial_bindings.dart';
import 'localization/app_localization.dart';

void main() {
  runApp(const MyApp());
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