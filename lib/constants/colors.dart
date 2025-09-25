import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryPurple = Color(0xFF6C5CE7); // legacy (avoid using going forward)
  static const Color primaryBlue = Color(0xFF0A58CA); // HomePage seed color
  static const Color secondaryBlue = Color(0xFF4A90E2); // complementary blue
  static const Color accentPink = Color(0xFFFF7EB3);
  static const Color buttonPrimary = Color(0xFF0A58CA);
  static const Color buttonText = Colors.white;
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color borderFocused = Color(0xFF0A58CA);

  // Gradients aligned with HomePage blue theme
  static const Gradient defaultGradient = LinearGradient(
    colors: [primaryBlue, secondaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient secondaryGradient = LinearGradient(
    colors: [secondaryBlue, primaryBlue],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}
