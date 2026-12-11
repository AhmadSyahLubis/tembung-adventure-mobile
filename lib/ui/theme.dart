import 'package:flutter/material.dart';

class AppColors {
  static const Color ink = Color(0xFF14181F);
  static const Color inkDeep = Color(0xFF101319);
  static const Color panel = Color(0xFF171B21);
  static const Color card = Color(0xFF272A2F);
  static const Color cardAlt = Color(0xFF292E34);
  static const Color paper = Color(0xFFF4EAD5);
  static const Color paperWarm = Color(0xFFFFF3D8);
  static const Color muted = Color(0xFFBBB6AB);
  static const Color gold = Color(0xFFEBA85F);
  static const Color goldBright = Color(0xFFF5BD78);
  static const Color red = Color(0xFFA34030);
  static const Color hpGreen = Color(0xFFD5D99C);
  static const Color meterAmber = Color(0xFFE4A462);
  static const Color line = Color(0x47FFFFFF);
  static const Color border = Color(0x33FFFFFF);
}

class AppText {
  static const String displayFont = 'BarlowCondensed';

  static TextStyle display(double size, {Color color = AppColors.paper}) =>
      TextStyle(
        fontFamily: displayFont,
        fontWeight: FontWeight.w900,
        fontSize: size,
        height: 0.96,
        letterSpacing: -0.5,
        color: color,
      );

  static const TextStyle eyebrow = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 2.4,
    color: AppColors.gold,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.ink,
    colorScheme: const ColorScheme.dark(
      surface: AppColors.ink,
      primary: AppColors.gold,
      onPrimary: AppColors.ink,
      secondary: AppColors.paper,
      onSecondary: AppColors.ink,
    ),
    useMaterial3: true,
  );
}
