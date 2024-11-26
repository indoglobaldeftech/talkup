import '../../app_export.dart';
import 'controller/splash_controller.dart';

class SplashScreen extends GetWidget<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
        child: Scaffold(
      backgroundColor: primaryColor,
      body: CustomBackground(
        widgetChild: Center(
          child:  Text("This is Sample"),
        ),
      ),
    ));
  }
}
