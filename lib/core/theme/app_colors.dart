import 'package:flutter/material.dart';

class AppColors {
  // Brand Primary & Accents
  static const Color primary = Color(0xFF00B894); // Uplifting Emerald Green
  static const Color primaryLight = Color(0xFF55EFC4);
  static const Color primaryDark = Color(0xFF009374);

  static const Color secondary = Color(0xFF0984E3); // Serene Sky Blue
  static const Color accent = Color(0xFF6C5CE7); // Intuitive Purple
  static const Color warning = Color(0xFFF39C12); // Amber for streaks
  static const Color danger = Color(0xFFFF4757); // Coral Red for SOS & triggers
  static const Color success = Color(0xFF2ED573);

  // Light-Mode Onboarding & Component System Palette (High Contrast)
  static const Color softSurfaceGray = Color(0xFFF8FAFC);
  static const Color warmNeutralSurface = Color(0xFFF6F4EF);
  static const Color primaryBlue = Color(0xFF0C3C60);

  // Quit Mode Dashboard Palette (Reference-Matched Warm Cream System)
  static const Color quitCreamBg = Color(0xFFF9F6F0);
  static const Color quitTopBarSurface = Color(0xFFFFFCF7);
  static const Color quitDomeTint = Color(0xFFF7ECE3);
  static const Color quitBorderWarm = Color(0xFFD5CCC0);
  static const Color quitMutedText = Color(0xFF524D46);
  static const Color quitSecondaryInk = Color(0xFF34302A);
  static const Color quitDarkInk = Color(0xFF161A20);
  static const Color quitOrange = Color(0xFFE47B46);
  static const Color quitMilestoneMint = Color(0xFFDCECE6);
  static const Color quitMilestoneBorder = Color(0xFFBBD7CD);
  static const Color quitMilestoneGreen = Color(0xFF1F5747);
  static const Color quitPeachBg = Color(0xFFFCE9DD);
  static const Color quitNavNavy = Color(0xFF162744);
  static const Color quitMoonAccent = Color(0xFFF4C095);

  // SOS Experience Palette (Dark Navy + Muted Lavender + Peach Editorial System)
  static const Color sosNavyBg = Color(0xFF0D192C);
  static const Color sosCardNavy = Color(0xFF172540);
  static const Color sosCardLavender = Color(0xFF252A4A);
  static const Color sosCardBorder = Color(0xFF2C3B5B);
  static const Color sosLavenderBorder = Color(0xFF454B78);
  static const Color sosWarmWhite = Color(0xFFF7F2EA);
  static const Color sosBodyText = Color(0xFFCBD4E4);
  static const Color sosMutedText = Color(0xFF9AA7BD);
  static const Color sosPeach = Color(0xFFF3B387);
  static const Color sosPeachSoft = Color(0x26F3B387);
  static const Color sosUrgentSurface = Color(0xFF142138);
  static const Color slateText = Color(0xFF334155); // Slate Text (#334155)
  static const Color slateMuted = Color(0xFF64748B);
  static const Color accentCyan = Color(0xFF31C1D7); // Accent Cyan (#31C1D7)
  static const Color baseWhite = Color(0xFFFFFFFF);
  static const Color borderLightGray = Color(0xFFCBD5E1); // Crisp, defined border
  static const Color cardSelectedBg = Color(0xFFEFF9FB);

  // Backgrounds & Surfaces (Dark Theme Default for modern mindfulness apps)
  static const Color backgroundDark = Color(0xFF0B132B); // Deepest Midnight
  static const Color surfaceDark = Color(0xFF1C2541); // Card Surface
  static const Color surfaceDarkLight = Color(0xFF3A506B); // Elevated Cards / Chips
  static const Color borderDark = Color(0x22FFFFFF);

  // Backgrounds & Surfaces (Light Theme)
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceLightHover = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Text Colors
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textMutedDark = Color(0xFF64748B);

  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF94A3B8);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00B894), Color(0xFF00CEC9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient streakGradient = LinearGradient(
    colors: [Color(0xFFF39C12), Color(0xFFE67E22)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1C2541), Color(0xFF161E36)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sosGradient = LinearGradient(
    colors: [Color(0xFFFF4757), Color(0xFFFF6B81)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
