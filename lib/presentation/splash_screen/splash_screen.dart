// lib/screens/splash_screen.dart
import '../../app_export.dart';
import '../../widgets/custom_image_view.dart';
import 'controller/splash_controller.dart';

class SplashScreen extends GetWidget<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            color: whiteColor,
            image: DecorationImage(
              image: AssetImage(ImageConstant.imgBackground),
              fit: BoxFit.cover,
              opacity: 0.2, // Adjust opacity as needed
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    CustomImageView(
                      width: 200,
                      imagePath: ImageConstant.imgLogo,
                    ),
                    const SizedBox(height: 24),
                    // Linear Progress Bar
                    SizedBox(
                      width: 200,
                      height: 4,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: const LinearGradient(
                            colors: [
                              blueColor, // Dark blue
                              redColor, // Medium blue
                              greenColor, // Light blue
                              yellowColor, // Lighter blue
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                        child: const LinearProgressIndicator(
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.black54),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // App Version (Bottom Center)
              const Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Text(
                  "V.1.0.0",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: blackColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
