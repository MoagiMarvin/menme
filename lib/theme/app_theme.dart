import 'package:flutter/material.dart';

class AppTheme {
  static const Color blueTheme = Color(0xFF4F6CAD);
  static const Color oliveTheme = Color(0xFF6B8E23); // Dark olive green
  static const Color blackTheme = Colors.black87; // Clean black accents
  
  static Color currentTheme = blueTheme; // Default theme
  
  // Theme colors
  static Color get primaryColor => currentTheme;
  static Color get primaryLight => currentTheme.withOpacity(0.1);
  static Color get primaryDark => _getDarkerShade(currentTheme);
  
  // Get darker shade of current theme
  static Color _getDarkerShade(Color color) {
    if (color == blueTheme) return const Color(0xFF3A5490);
    if (color == oliveTheme) return const Color(0xFF556B1D);
    return Colors.black54;
  }
  
  // Price color based on theme
  static Color get priceColor {
    if (currentTheme == blackTheme) return Colors.black87;
    return currentTheme;
  }
  
  // Text colors
  static Color get textPrimary {
    return const Color(0xFF2D3142);
  }
  
  static Color get textSecondary {
    return Colors.grey[600]!;
  }
  
  // Background colors
  static Color get backgroundColor {
    return Colors.grey[100]!;
  }
  
  static Color get cardBackground {
    return Colors.white;
  }
  
  // Icon colors
  static Color get iconColor {
    return Colors.grey[600]!;
  }
  
  // Switch theme method
  static void switchTheme(ThemeType type) {
    switch (type) {
      case ThemeType.blue:
        currentTheme = blueTheme;
        break;
      case ThemeType.olive:
        currentTheme = oliveTheme;
        break;
      case ThemeType.black:
        currentTheme = blackTheme;
        break;
    }
  }
}

enum ThemeType { blue, olive, black }