import 'package:flutter/material.dart';

/// Palette SkillMirror (identique à la maquette).
class AppColors {
  AppColors._();

  // Marque
  static const primary = Color(0xFF6A4CFF); // violet : boutons, accents
  static const onPrimary = Colors.white;
  static const secondary = Color(0xFF8B74FF); // violet clair : hover, badges
  static const action = Color(0xFF22C1FF); // bleu : évaluation, progrès

  // États
  static const success = Color(0xFF22C55E); // validé, prêt
  static const warning = Color(0xFFF59E0B); // en cours
  static const danger = Color(0xFFEF4444); // à améliorer

  // Neutres (mode clair, valeurs de la maquette)
  static const background = Color(0xFFF5F7FF);
  static const card = Color(0xFFFFFFFF);
  static const cardBorder = Color(0xFFE4E8F7);
  static const textPrimary = Color(0xFF1E293B);
  static const textSecondary = Color(0xFF64748B);

  // Couleurs des icônes de rôles
  static const jobSeeker = primary;
  static const recruiter = secondary;
}