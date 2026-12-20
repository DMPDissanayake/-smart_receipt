import 'package:flutter/material.dart';

import '../../utils/enums.dart';

class AppColors {
  static ThemeType _currentTheme = ThemeType.light;

  AppColors({
    required this.primaryColor,
    required this.nonChangeWhite,
    required this.nonChangeBlack,
    required this.blackTextColor,
    required this.greyColor01,
    required this.greenColor,
    required this.redTextColor1,
    required this.errorColor,
    required this.widgetBorderColor,
    required this.desabledAppButtonColor,
    required this.desabledAppButtonTextColor,
  });

  Color primaryColor;
  Color nonChangeWhite;
  Color nonChangeBlack;
  Color blackTextColor;
  Color greyColor01;
  Color greenColor;
  Color redTextColor1;
  Color errorColor;
  Color widgetBorderColor;
  Color desabledAppButtonColor;
  Color desabledAppButtonTextColor;

  static AppColors initColors() {
    if (_currentTheme == ThemeType.light) {
      return initializeLightColors();
    } else {
      return initializeDarkColors();
    }
  }

  static void setTheme(ThemeType theme) {
    _currentTheme = theme;
  }

  static AppColors initializeLightColors() {
    return AppColors(
      primaryColor: const Color(0xFF6366F1),
      nonChangeWhite: Colors.white,
      nonChangeBlack: Colors.black,
      blackTextColor: const Color(0xFF0F0F0F),
      greyColor01: Colors.grey.shade300,
      greenColor: Colors.green,
      redTextColor1: Colors.red,
      errorColor: Colors.red,
      widgetBorderColor: Colors.black.withValues(alpha: 0.5),
      desabledAppButtonColor: Colors.black.withValues(alpha: 0.2),
      desabledAppButtonTextColor: Colors.black.withValues(alpha: 0.5),
    );
  }

  static AppColors initializeDarkColors() {
    return AppColors(
      primaryColor: const Color(0xFF1B1E23),
      nonChangeWhite: Colors.white,
      nonChangeBlack: Colors.black,
      blackTextColor: const Color(0xFF0F0F0F),
      greyColor01: Colors.grey.shade300,
      greenColor: Colors.green,
      redTextColor1: Colors.red,
      errorColor: Colors.red,
      widgetBorderColor: Colors.black.withValues(alpha: 0.5),
      desabledAppButtonColor: Colors.black.withValues(alpha: 0.2),
      desabledAppButtonTextColor: Colors.black.withValues(alpha: 0.5),
    );
  }
}
