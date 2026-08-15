import 'package:flutter/material.dart';

/// Palette de marque TechMarket : navy profond + cyan + ambre.
/// Choisie pour un rendu "tech premium", loin des templates Material
/// par défaut (pas de bleu/violet générique).
class AppColors {
  const AppColors._();

  static const Color navyDark = Color(0xFF0A0E1A);
  static const Color navy = Color(0xFF0F1729);
  static const Color navySurface = Color(0xFF161F35);
  static const Color navySurfaceElevated = Color(0xFF1E2A44);

  static const Color cyan = Color(0xFF00D9C0);
  static const Color cyanDim = Color(0xFF0A8C7C);
  static const Color amber = Color(0xFFFFB020);

  static const Color textPrimary = Color(0xFFF4F6FB);
  static const Color textSecondary = Color(0xFF9AA5B8);
  static const Color textMuted = Color(0xFF5C6680);

  static const Color success = Color(0xFF37D67A);
  static const Color error = Color(0xFFFF5C6C);
  static const Color border = Color(0xFF283350);
}
