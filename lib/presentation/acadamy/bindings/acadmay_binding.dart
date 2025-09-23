import 'package:get/get.dart';

import '../controller/acadamy_controller.dart';

class AcademyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AcademyController>(() => AcademyController());
  }
}