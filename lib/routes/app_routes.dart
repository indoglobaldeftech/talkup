import 'package:talkup/presentation/acadamy/view/academy_section_screen.dart';
import 'package:talkup/presentation/add_minutes_screen/bindings/payment_binding.dart';
import 'package:talkup/presentation/add_minutes_screen/view/payment_screen.dart';
import 'package:talkup/presentation/chat_screen/bindings/chat_binding.dart';
import 'package:talkup/presentation/chat_screen/view/chat_screen.dart';
import 'package:talkup/presentation/dashboard_screen/bindings/drawer_binding.dart';
import 'package:talkup/presentation/dashboard_screen/view/main_screen.dart';
import 'package:talkup/presentation/setting/view/review_screen.dart';
import '../app_export.dart';
import '../presentation/acadamy/bindings/acadmay_binding.dart';
import '../presentation/acadamy/view/acadamy_screen.dart';
import '../presentation/add_minutes_screen/view/payment_success.dart';
import '../presentation/auth_screen/bindings/auth_binding.dart';
import '../presentation/auth_screen/bindings/onboarding_binding.dart';
import '../presentation/auth_screen/view/login_screen.dart';
import '../presentation/auth_screen/view/onboarding_screen.dart';
import '../presentation/auth_screen/view/otp_screen.dart';
import '../presentation/chat_scan_screen/bindings/chat_scan_binding.dart';
import '../presentation/chat_scan_screen/view/chat_scan_screen.dart';
import '../presentation/intro_screen/bindings/intro_binding.dart';
import '../presentation/intro_screen/view/intro_screen.dart';
import '../presentation/intro_screen/view/intro_screen_animated.dart';
import '../presentation/setting/bindings/voice_setting_binding.dart';
import '../presentation/setting/view/voice_setting_screen.dart';
import '../presentation/splash_screen/binding/splash_binding.dart';
import '../presentation/splash_screen/splash_screen.dart';

class AppRoutes {
  static const String splashScreen = '/splash_screen';
  static const String loginScreen = '/login_screen';
  static const String otpScreen = '/otp_screen';
  static const String chatScreen = '/chat_screen';
  static const String chatScanScreen = '/chat_scan_screen';
  static const String mainScreen = '/main_screen';
  static const String introScreen = '/intro';
  static const String payment = '/payment';
  static const String onboarding = '/onboarding';
  static const String setting = '/setting';
  static const String paymentSuccess = '/payment_success';
  static const String feedbackScreen = '/feedback_screen';
  static const String academyScreen = '/academy_screen';
  static const String academySelection = '/academy_selection_screen';

  static List<GetPage> pages = [
    GetPage(
      name: splashScreen,
      page: () => const SplashScreen(),
      bindings: [
        SplashBinding(),
      ],
    ),
    GetPage(
      name: introScreen,
      page: () => const IntroScreen(),
      binding: IntroBinding(),
    ),
    GetPage(
      name: loginScreen,
      page: () => const LoginScreen(),
      bindings: [
        AuthBinding(),
      ],
    ),
    GetPage(
      name: otpScreen,
      page: () => const OtpScreen(),
      bindings: [
        AuthBinding(),
      ],
    ),
    GetPage(
      name: onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: chatScreen,
      page: () => const ChatScreen(),
      bindings: [
        ChatBinding(),
      ],
    ),
    GetPage(
      name: chatScanScreen,
      page: () => const ChatScanScreen(),
      bindings: [
        ChatScanBinding(),
      ],
    ),
    GetPage(
      name: mainScreen,
      page: () => MainScreen(),
      bindings: [
        DrawerBinding(),
      ],
    ),
    GetPage(
      name: payment,
      page: () => const PaymentScreen(),
      bindings: [
        PaymentBinding(),
      ],
    ),
    GetPage(
      name: setting,
      page: () => const VoiceSettingScreen(),
      bindings: [
        VoiceSettingBinding(),
      ],
    ),
    GetPage(
      name: paymentSuccess,
      page: () => const PaymentSuccess(),
      bindings: [
        PaymentBinding(),
      ],
    ),
    GetPage(
      name: feedbackScreen,
      page: () => FeedbackScreen(),
      bindings: [
        VoiceSettingBinding(),
      ],
    ),
    GetPage(
      name: academyScreen,
      page: () => AcademyScreen(),
      bindings: [
        AcademyBinding(),
      ],
    ),
    GetPage(
      name: academySelection,
      page: () => AcademySectionScreen(),
      bindings: [
        AcademyBinding(),
      ],
    )

    /*GetPage(
      name: dashBoardScreen,
      page: () => const DashboardScreen(),
      bindings: [
        DashboardBinding(),
      ],
    ), GetPage(
      name: loginScreen,
      page: () => const LoginScreen(),
      bindings: [
        LoginBinding(),
      ],
    ),GetPage(
      name: otpScreen,
      page: () => const OtpVerificationScreen(),
      bindings: [
        OtpVerificationBinding(),
      ],
    ),GetPage(
      name: registerScreen,
      page: () => const RegisterScreen(),
      bindings: [
        RegisterBinding(),
      ],
    ),GetPage(
      name: searchScreen,
      page: () => const SearchNearScreen(),
      bindings: [
        SearchBinding(),
      ],
    ),GetPage(
      name: profileScreen,
      page: () => const ProfileScreen(),
      bindings: [
        ProfileBinding(),
      ],
    ),GetPage(
      name: paymentHistoryScreen,
      page: () => const PaymentHistoryScreen(),
      bindings: [
        PaymentHistoryBinding(),
      ],
    ),
    GetPage(
      name: notification,
      page: () => const NotificationScreen(),
      bindings: [
        NotificationBinding(),
      ],
    ),
    GetPage(
      name: productDetails,
      page: () => const ProductDetailScreen(),
      bindings: [
        ProductDetailBinding(),
      ],
    ),
    GetPage(
      name: payTo,
      page: () =>  PayScreen(),
      bindings: [
        PayBinding(),
      ],
    ),

    GetPage(
      name: location,
      page: () =>  LocationScreen(),
      bindings: [
        LocationBinding(),
      ],
    ),
    GetPage(
      name: comingsoon,
      page: () =>  const ComingSoonScreen(),
      bindings: [
        ComingSoonBinding(),
      ],
    ),
    GetPage(
      name: razorpay,
      page: () =>   const MyRazorPay(title: "Razopay",),
      bindings: [
        RazorPayBinding(),
      ],
    ),
    GetPage(
      name: editProfile,
      page: () =>   const EditProfileScreen(),
      bindings: [
        EditProfileBinding(),
      ],
    ),*/
  ];
}
