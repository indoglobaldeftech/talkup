import '../app_export.dart';

class CustomBackground extends StatelessWidget {
  const CustomBackground({super.key,this.widgetChild});
  final Widget? widgetChild;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin:  EdgeInsets.only(bottom: 10.h, top: 5.h, left: 10.h, right: 10.h),
      height: double.maxFinite,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(ImageConstant.imAllBg),
          fit: BoxFit.cover,
          opacity: 0.2, // Adjust opacity as needed
        ),
      ),

      child: widgetChild,
    );
  }
}
