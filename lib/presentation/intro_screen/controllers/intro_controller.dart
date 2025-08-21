import 'package:get/get.dart';

import '../../../app_export.dart';
import '../model/intro_model.dart';

class IntroController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;
  final prefs = Get.find<PrefUtils>();
  // Intro data
  final List<IntroModel> introPages = [
    IntroModel(
      image: 'assets/images/intro5.jpg',
      title: 'Welcome to Our App',
      description: 'Discover amazing features and get the best experience with our application.',
    ),
    IntroModel(
      image: 'assets/images/intro6.jpg',
      title: 'Easy to Use',
      description: 'Our intuitive design makes it simple for anyone to navigate and enjoy all features.',
    ),
    IntroModel(
      image: 'assets/images/intro_image2.png',
      title: 'Get Started',
      description: 'Ready to begin your journey? Let\'s get you set up and ready to go!',
    ),
  ];

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  // Navigate to next page
  void nextPage() {
    if (currentPage.value < introPages.length - 1) {
      currentPage.value++;
      pageController.animateToPage(
        currentPage.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Last page - go to main app
      completeIntro();
    }
  }

  // Skip to last page
  void skipToEnd() {
    currentPage.value = introPages.length - 1;
    pageController.animateToPage(
      currentPage.value,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  // Complete intro and navigate to main app
  void completeIntro() {
    // Save that user has seen intro
    prefs.putBool(hasSeenIntro, true);
    // Navigate to login or main screen
    Get.offAllNamed('/login'); // or wherever you want to navigate
  }

  // Handle page change
  void onPageChanged(int page) {
    currentPage.value = page;
  }

  // Check if current page is last page
  bool get isLastPage => currentPage.value == introPages.length - 1;
}
