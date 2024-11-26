import '../../api_service/api_controller.dart';
import '../../app_export.dart';
import '../network/connectivity.dart';
class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.put(PrefUtils());
    Get.put(ApiController());
    Connectivity connectivity = Connectivity();
    Get.put(NetworkInfo(connectivity));
    Get.put(ConnectionStatus);
  }
}
