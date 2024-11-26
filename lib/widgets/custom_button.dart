import '../app_export.dart';
import '../app_themes.dart';

class CustomActionButton extends StatelessWidget {
  final String text;
  final Color? bgColor;
  final Color? textColor;
  final double? textSize;
  final double? width;
  final double? height;
  final double? radius;
  final VoidCallback onPressed;

   const CustomActionButton({
    super.key,
    required this.text,
    this.bgColor,
    this.textColor,
    this.textSize,
    this.height,
    this.width,
    this.radius,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
     onTap: onPressed
      , child: Container(
        width: width,
        height: height,
        alignment: FractionalOffset.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(radius!),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontFamily: CustomTheme.lightThemeFont,
            fontWeight: FontWeight.w600,
            fontSize: 18.v,
          ),
        ),
      ),
    );
  }
}

class RoundedButtonButton extends StatelessWidget {
  final String? txt;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final double? height;
  final double? width;

  const RoundedButtonButton(
      {Key? key,
      this.txt,
      this.color,
      this.textColor,
      this.borderColor,
      @required this.height,
      @required this.width})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      alignment: FractionalOffset.center,
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor!,
          style: BorderStyle.solid,
          width: 1.0,
        ),
        color: color,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        txt ?? "",
        style: TextStyle(
          color: textColor,
          fontFamily: CustomTheme.lightThemeFont,
          fontWeight: FontWeight.w400,
          fontSize: 14,
        ),
      ),
    );
  }
}
