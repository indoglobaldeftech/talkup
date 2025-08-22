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
      image: 'assets/images/intro1.png',
      title: 'Welcome to TalkUp',
      description: 'Break language barriers instantly! Translate speech, text, and conversations in real-time across 100+ languages.',
    ),
    IntroModel(
      image: 'assets/images/intro2.png',
      title: 'Speak & Translate',
      description: 'Simply speak into your phone and hear instant translations. Perfect for travel, business, and connecting with people worldwide.',
    ),
    IntroModel(
      image: 'assets/images/intro3.png',
      title: 'Connect Globally',
      description: 'Ready to communicate without limits? Start your journey to seamless global conversations today!',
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
    Get.offAllNamed(AppRoutes.loginScreen); // or wherever you want to navigate
  }

  // Handle page change
  void onPageChanged(int page) {
    currentPage.value = page;
  }

  // Check if current page is last page
  bool get isLastPage => currentPage.value == introPages.length - 1;
}
