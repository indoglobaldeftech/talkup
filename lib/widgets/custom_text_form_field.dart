import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gradient_borders/input_borders/gradient_outline_input_border.dart';

import '../app_export.dart'; // Replace this with actual imports if needed


class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    this.alignment,
    this.width,
    this.height,
    this.controller,
    this.focusNode,
    this.autofocus = true,
    this.textStyle,
    this.obscureText = false,
    this.textInputAction = TextInputAction.next,
    this.textInputType = TextInputType.text,
    this.maxLines = 1,
    this.hintText,
    this.labelText,
    this.hintStyle,
    this.labelStyle,
    this.prefix,
    this.prefixConstraints,
    this.suffix,
    this.suffixConstraints,
    this.contentPadding,
    this.borderDecoration,
    this.fillColor,
    this.filled = true,
    this.readOnly = false,
    this.validator,
    this.maxLength = 50,
    this.inputFormatters,
    this.cursorColor,
    this.onFieldSubmitted,
  });

  final Alignment? alignment;
  final double? width;
  final double? height;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final TextStyle? textStyle;
  final bool obscureText;
  final TextInputAction textInputAction;
  final TextInputType textInputType;
  final int maxLines;
  final int maxLength;
  final String? hintText;
  final String? labelText;
  final TextStyle? hintStyle;
  final TextStyle? labelStyle;
  final Widget? prefix;
  final BoxConstraints? prefixConstraints;
  final Widget? suffix;
  final BoxConstraints? suffixConstraints;
  final EdgeInsets? contentPadding;
  final InputBorder? borderDecoration;
  final Color? fillColor;
  final bool filled;
  final bool readOnly;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final Color? cursorColor;
  final Function(String)? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    Widget textField = SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        cursorColor: cursorColor ?? Colors.black, // ✅ Fixed herecursorColor: cursorColor ?? Colors.black, // ✅ Fixed here
        autofocus: autofocus,
        obscureText: obscureText,
        textInputAction: textInputAction,
        keyboardType: textInputType,
        maxLines: obscureText ? 1 : maxLines,
        maxLength: maxLength,
        style: textStyle,
        decoration: _buildDecoration(),
        validator: validator,
        readOnly: readOnly,
        inputFormatters: inputFormatters,
        onFieldSubmitted: onFieldSubmitted,
      ),
    );

    return alignment != null
        ? Align(alignment: alignment!, child: textField)
        : textField;
  }

  InputDecoration _buildDecoration() {
    return InputDecoration(
      labelText: labelText,
      labelStyle: labelText != null ? labelStyle : null,
      hintText: hintText,
      hintStyle: hintStyle,
      prefixIcon: prefix,
      prefixIconConstraints: prefixConstraints,
      suffixIcon: suffix,
      suffixIconConstraints: suffixConstraints,
      counterText: '',
      contentPadding: contentPadding ??
          (height != null
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 0)
              : const EdgeInsets.symmetric(horizontal: 12, vertical: 16)),
      fillColor: fillColor ?? Colors.white,
      filled: filled,
      border: borderDecoration ?? _defaultBorder(),
      enabledBorder: borderDecoration ?? _defaultBorder(),
      focusedBorder: borderDecoration ?? _defaultBorder(),
    );
  }

  // Replace your _defaultBorder method with this:
  GradientOutlineInputBorder _defaultBorder() {
    return const GradientOutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      gradient: LinearGradient(
        colors: [
          Color(0xFF808080), // Purple
          Color(0xFF808080), // Purple
          Color(0xFF808080), // Purple
          // Color(0xFFBC7598), // Pink
          // Color(0xFF9475D9), // Light purple
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      width: 1,
    );
  }
}