import '../app_export.dart';

class CustomHeading extends StatelessWidget {
  CustomHeading(this.text,
      {super.key,
      this.color,
      this.fontWeight,
      this.fontSize,
      this.textAlign,
      this.fontStyle,this.fontFamily});

  String? text;
  Color? color;
  FontWeight? fontWeight;
  double? fontSize;
  TextAlign? textAlign;
  FontStyle? fontStyle;
  String? fontFamily;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text!,
        style: TextStyle(
            color: color ?? blackColor,
            fontSize: fontSize ?? 16.h,
            fontFamily: fontFamily ?? "Gilroy",
            fontWeight: fontWeight ?? FontWeight.w600,
        ),
        textAlign: textAlign ?? TextAlign.start,
      ),
    );
  }
}
