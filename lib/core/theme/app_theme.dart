import 'package:flutter/material.dart';

// ✅ تعريف الثيم المخصص كمتغير ثابت
final ThemeData appTheme = ThemeData(
  fontFamily: 'Poppins',

  textTheme: const TextTheme(
    displayLarge: TextStyle(fontWeight: FontWeight.w600),
    displayMedium: TextStyle(fontWeight: FontWeight.w600),
    headlineLarge: TextStyle(fontWeight: FontWeight.w600),
    headlineMedium: TextStyle(fontWeight: FontWeight.w600),
    headlineSmall: TextStyle(fontWeight: FontWeight.w600),

    titleLarge: TextStyle(fontWeight: FontWeight.w600),
    titleMedium: TextStyle(fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontWeight: FontWeight.w600),

    labelLarge: TextStyle(fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontWeight: FontWeight.w600),
    labelSmall: TextStyle(fontWeight: FontWeight.w600),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      textStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontFamily: 'Poppins',
      ),
    ),
  ),

  useMaterial3: true,
);
