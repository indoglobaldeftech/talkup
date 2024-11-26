import '../app_export.dart';
import '../presentation/splash_screen/binding/splash_binding.dart';
import '../presentation/splash_screen/splash_screen.dart';

class AppRoutes {
  static const String splashScreen = '/splash_screen';
  static const String loginScreen = '/login_screen';
  // static const String dashBoardScreen = '/dashboard_screen';
  // static const String otpScreen = '/otp_screen';
  // static const String registerScreen = '/register_screen';
  // static const String searchScreen = '/search_screen';
  // static const String profileScreen = '/profile_screen';
  // static const String paymentHistoryScreen = '/payment_history_screen';
  // static const String notification = '/notification_screen';
  // static const String productDetails = '/product_Details_screen';
  // static const String payTo = '/pay_to_screen';
  // static const String location = '/location';
  // static const String comingsoon = '/comingsoon';
  // static const String razorpay = '/razorpay';
  // static const String editProfile = '/edit_profile';

  static List<GetPage> pages = [
    GetPage(
      name: splashScreen,
      page: () => const SplashScreen(),
      bindings: [
        SplashBinding(),
      ],
    ),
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
