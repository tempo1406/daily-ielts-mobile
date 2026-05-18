import 'package:flutter/material.dart';

class WritingColors {
  static const Color background = Color(0xFFFCFCFC);
  static const Color accent = Color(0xFFF9B208);
  static const Color textPrimary = Color(0xFF1E1E1E);
  static const Color textSecondary = Color(0xFF757575);

  // Card background colors
  static const Color paragraphBg = Color(0xFFFFF6E5);
  static const Color sentenceBg = Color(0xFFE7F3FF);
  static const Color ieltsBg = Color(0xFFFFE9EB);

  // Feedback colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFFF9800);

  // Container colors
  static const Color containerBg = Color(0xFFF7F7F7);
  static const Color border = Color(0xFFE5E5E5);
}

/// Writing Practice Text Styles
class WritingTextStyles {
  static const String fontFamily = 'Poppins';

  static const TextStyle heading1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: WritingColors.textPrimary,
  );

  static const TextStyle heading2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: WritingColors.textPrimary,
  );

  static const TextStyle heading3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: WritingColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    color: WritingColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    color: WritingColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    color: WritingColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    color: WritingColors.textSecondary,
  );
}

/// Common border radius values
class WritingBorderRadius {
  static BorderRadius small = BorderRadius.circular(8);
  static BorderRadius medium = BorderRadius.circular(12);
  static BorderRadius large = BorderRadius.circular(16);
  static BorderRadius extraLarge = BorderRadius.circular(20);
}

/// Common shadow values
class WritingShadows {
  static List<BoxShadow> light = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> medium = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}
