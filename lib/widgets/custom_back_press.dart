import '../app_export.dart';
import 'custom_image_view.dart';

class CustomBackPress extends StatelessWidget{
   CustomBackPress({super.key,this.onTap,this.icon});
   VoidCallback? onTap;
   Color? icon;
  @override
  Widget build(BuildContext context) {
    return  GestureDetector(
      onTap: onTap!,
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: CustomImageView(
          width: 20,
          height: 20,
          imagePath: ImageConstant.imgBackPress,
          alignment: Alignment.centerLeft,
          color: icon ?? null,
        ),
      ),
    );
  }
}
class CustomBackPressName extends StatelessWidget{
  CustomBackPressName({super.key,this.onTap,this.icon,this.name});
  VoidCallback? onTap;
  Color? icon;
  String? name;
  @override
  Widget build(BuildContext context) {
    return  Row(
      children: [
        GestureDetector(
          onTap: onTap!,
          child: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: CustomImageView(
              width: 20,
              height: 20,
              imagePath: ImageConstant.imgBackPress,
              alignment: Alignment.centerLeft,
              color: icon ?? null,
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.only( right: 20),
              child: CustomHeading(
                name,
                fontSize: 18.h,
                fontFamily: "Gilroy-Regular",
                color: secondaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

}
