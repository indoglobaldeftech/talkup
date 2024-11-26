import '../app_export.dart';

class CustomTextField extends StatefulWidget {
  CustomTextField(
      this.controller,
      {super.key,
      this.hintText,
      this.textStyle,
      this.maxLength,
      this.cursorColor,
      this.keyboardType,
      this.textInputAction,
      this.onChange});

  TextEditingController? controller;
  TextStyle? textStyle;
  int? maxLength;
  Color? cursorColor;
  TextInputType? keyboardType;
  TextInputAction? textInputAction;
  String? hintText;
  String? Function(String)? onChange;
  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {

  // The onChange callback
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 12),
      child: TextField(
        style: widget.textStyle ?? const TextStyle(color: Colors.black),
        controller: widget.controller,
        maxLength: widget.maxLength ?? 50,
        cursorColor: widget.cursorColor ?? textFieldColor,
        keyboardType: widget.keyboardType ?? TextInputType.text,
        textInputAction: widget.textInputAction ?? TextInputAction.next,
        onChanged: (value) {
          widget.onChange!(value);
        },
        decoration:  InputDecoration(
            counterText: "",
            border: InputBorder.none, // Change the color here
            hintText: widget.hintText ?? "MOBILE NUMBER",
            hintStyle:   TextStyle(color: widget.cursorColor ?? textFieldColor)),
      ),
    );
  }
}
