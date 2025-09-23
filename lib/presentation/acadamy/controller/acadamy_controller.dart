import '../../../app_export.dart';
import 'package:get/get.dart';
class AcademyController extends GetxController {
  // Reactive selected values
  RxString baseLanguage = "English".obs;
  RxString learnLanguage = "Spanish".obs;
  // Language list
   List<String> languages = [
    "English",
    "Spanish",
    "Hindi",
    "French",
    "German",
    // Add more
  ];

  // Section names for navigation
  final List<String> sections = [
    "Basic",
    "Advance",
    "Practice",
    "Exam",
    "My Certificate",
  ];

  // The current language being learned (e.g., from your GetX flow)


  @override
  void onInit() {
    super.onInit();
    languages = supportedLanguages.values.map((lang) => lang['name']!).toList();
  }

}
