//
// import 'package:flutter/cupertino.dart';
//
// import '../app_export.dart';
// class CustomSwitch extends StatelessWidget {
//   CustomSwitch({
//     super.key,
//     required this.onChange,
//     this.alignment,
//     this.value,
//     this.width,
//     this.height,
//     this.margin,
//   });
//
//   final Alignment? alignment;
//
//   bool? value;
//
//   final Function(bool) onChange;
//
//   final double? width;
//
//   final double? height;
//
//   final EdgeInsetsGeometry? margin;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//         height: height,
//         width: width,
//         margin: margin,
//         child:switchWidget);
//   }
//
//   Widget get switchWidget => Transform.scale(
//      scale: 0.6,
//     child: CupertinoSwitch(
//           value: value ?? false,
//           trackColor: orangeColorLight,
//           thumbColor: (value ?? false) ? orangeColor : orangeColor,
//           activeColor: orangeColorLight,
//           focusColor: orangeColorLight,
//           onChanged: (value) {
//             onChange(value);
//           },
//         ),
//   );
//
//
// }
