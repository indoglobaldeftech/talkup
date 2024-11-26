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
        color: primaryColor,
        border: Border.all(
          color: primaryColor!,
          style: BorderStyle.solid,
          width: 1.0,
        ),
        borderRadius:  BorderRadius.only(
            topLeft:  Radius.circular(10.h),
            topRight:  Radius.circular(10.h),
            bottomLeft: Radius.circular(10.h),
            bottomRight: Radius.circular(10.h)),
      ),
      child: widgetChild,
    );
  }
}