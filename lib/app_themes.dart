import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/constants/colors.dart';

class CustomTheme {
  static const lightThemeFont = "Lexend Deca", darkThemeFont = "Lexend Deca";
  // light theme
  static final lightTheme = ThemeData(
    primaryColor: lightThemeColor,
    brightness: Brightness.light,
    useMaterial3: true,
    snackBarTheme:  const SnackBarThemeData(
        backgroundColor: Colors.white
    ),
    fontFamily: lightThemeFont,
    switchTheme: SwitchThemeData(
      thumbColor:
      MaterialStateProperty.resolveWith<Color>((states) => lightThemeColor),
    ),

  );

  // dark theme
  static final darkTheme = ThemeData(
    primaryColor: darkThemeColor,
    brightness: Brightness.dark,
    useMaterial3: true,
    snackBarTheme:  const SnackBarThemeData(
      backgroundColor: Colors.black
    ),
    fontFamily: darkThemeFont,
    switchTheme: SwitchThemeData(
      trackColor:
      MaterialStateProperty.resolveWith<Color>((states) => darkThemeColor),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: black,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.w500,
        color: white,
        fontSize: 23, //20
      ),
      iconTheme: IconThemeData(color: darkThemeColor),
      elevation: 0,
      actionsIconTheme: IconThemeData(color: darkThemeColor),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: black,
        statusBarIconBrightness: Brightness.light,
      ),
    ),
  );

  // colors
  static Color lightThemeColor = primaryColor,
      white = Colors.white,
      black = Colors.black,
      orange = Colors.red,
      darkThemeColor = primaryColor;
}