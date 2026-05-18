import 'package:flutter/material.dart';

enum DifficultyLevel {
  easy,
  medium,
  hard;

  String get label {
    switch (this) {
      case DifficultyLevel.easy:
        return 'Easy';
      case DifficultyLevel.medium:
        return 'Medium';
      case DifficultyLevel.hard:
        return 'Hard';
    }
  }

  Color get color {
    switch (this) {
      case DifficultyLevel.easy:
        return const Color(0xFF56BA3F); // green
      case DifficultyLevel.medium:
        return const Color(0xFFFFB86C); // orange
      case DifficultyLevel.hard:
        return const Color(0xFFE34C4C); // red
    }
  }

  Color get backgroundColor {
    switch (this) {
      case DifficultyLevel.easy:
        return const Color(0xFFE8F5E9);
      case DifficultyLevel.medium:
        return const Color(0xFFFFF3E0);
      case DifficultyLevel.hard:
        return const Color(0xFFFFEBEE);
    }
  }
}
