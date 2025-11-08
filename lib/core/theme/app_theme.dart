import 'package:flutter/material.dart';
import 'package:task_manager_project/core/theme/app_color.dart';

final ThemeData appTheme = ThemeData(
  fontFamily: 'Poppins',

  textTheme: const TextTheme(
    displayLarge: TextStyle(fontWeight: FontWeight.w600),
    displaySmall: TextStyle(fontWeight: FontWeight.w400),
    headlineLarge: TextStyle(fontWeight: FontWeight.w600),
    headlineSmall: TextStyle(fontWeight: FontWeight.w400),

    titleMedium: TextStyle(fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontWeight: FontWeight.w400),

    labelMedium: TextStyle(fontWeight: FontWeight.w600),
    labelSmall: TextStyle(fontWeight: FontWeight.w400),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColor.primary5,

      textStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontFamily: 'Poppins',
      ),
    ),
  ),

  useMaterial3: true,
);
