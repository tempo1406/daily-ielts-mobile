import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Brand colors
  static const primary = Color(0xFF5B4B8A);
  static const primaryLight = Color(0xFFA49CD6);
  static const primaryDark = Color(0xFF372C7E);
  static const accent = Color(0xFF7C6EB1);

  static const gradientPrimary = LinearGradient(
    colors: [Color(0xFF7C6EB1), Color.fromARGB(255, 83, 67, 186)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientPrimaryLight = LinearGradient(
    colors: [Color.fromARGB(255, 156, 136, 241), Color(0xFF5D4BCB)],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  static const gradientPrimaryHightLight = LinearGradient(
    colors: [
      Color.fromARGB(255, 180, 168, 241),
      Color.fromARGB(255, 174, 162, 252),
    ],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  static const gradientBlueLight = LinearGradient(
    colors: [Color(0xFF4CB8FF), Color(0xFF2A6FD6)],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  static const gradientOrangeLight = LinearGradient(
    colors: [
      Color(0xFFFFB86C), // cam sáng
      Color(0xFFFF6B2D), // cam đậm
    ],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  static const gradientRedLight = LinearGradient(
    colors: [
      Color(0xFFE53E3E), // đỏ
      Color(0xFFFF6B6B), // đỏ nhạt
    ],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  // Text
  static const textPrimary = Color(0xFF2F3238);
  static const textSecondary = Color(0xFF686E7A);
  static const textDisabled = Color(0xFFA0A0A0);

  // Background
  static const background = Color(0xFFFCFCFC);
  static const backgroundSecondary = Color(0xFFF5F6FA);

  // Border
  static const border = Color(0xFFD9DBDE);

  // Status
  static const success = Color(0xFF56BA3F);
  static const warning = Color(0xFFEAC750);
  static const error = Color(0xFFE34C4C);
  static const info = Color(0xFF65ABCA);

  // Other
  static const orange = Color(0xFFFF8C00);
  static const orangeLight = Color.fromARGB(255, 238, 132, 82);
  static const orangeDark = Color.fromARGB(255, 166, 92, 1);

  static const red = Color(0xFFE53E3E);
  static const redLight = Color(0xFFFF6B6B);

  static const blue = Color(0xFF4F7DF9);
  static const blueLight = Color(0xFF63B3ED);

  static const green = Color(0xFF38A169);

  static const purple = Color(0xFF9F7AEA);

  static const black = Color.fromARGB(255, 13, 5, 5);
}
