import 'package:get/get.dart';
import '../controllers/counter_payment_controller.dart';

class CounterPaymentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CounterPaymentController());
  }
}