import 'package:flutter/material.dart';
import 'app_colors.dart';

/// TextStyles — "Obsidian Gold" Typography
///
/// FONT PHILOSOPHY:
///   Arabic  → Amiri (proper Islamic calligraphy feel)
///   English → Default Flutter font (clean, readable)
///
/// STRUCTURE:
///   1. Arabic styles
///   2. Dark theme styles  (heading1Dark, bodyMediumDark, etc.)
///   3. Light theme styles (heading1, bodyMedium, etc.)
///   4. Shared styles      (buttons, labels, gold text)
///   5. Short aliases      (h1, h2, h3, body — screens mein use ke liye)
class TextStyles {
  TextStyles._();

  // ══════════════════════════════════════════════════════
  // ARABIC — Amiri font, gold color
  // ══════════════════════════════════════════════════════

  /// Badi Quranic ayah — Quran screen, home ayah card
  static const TextStyle arabic = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 28,
    color: AppColors.gold,
    height: 2.2,
  );

  /// Medium Arabic — Duas, Islamic phrases
  static const TextStyle arabicSmall = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 20,
    color: AppColors.goldLight,
    height: 2.0,
  );

  /// Small Arabic — Tags, onboarding verse
  static const TextStyle arabicMicro = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 15,
    color: AppColors.goldLight,
    height: 1.8,
  );

  // ══════════════════════════════════════════════════════
  // DARK THEME — Warm white on obsidian black
  // app_theme.dart expects: heading1Dark, heading2Dark,
  // heading3Dark, bodyLargeDark, bodyMediumDark, bodySmallDark
  // ══════════════════════════════════════════════════════

  static const TextStyle heading1Dark = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.darkTextPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle heading2Dark = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.darkTextPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const TextStyle heading3Dark = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.darkTextPrimary,
    height: 1.4,
  );

  static const TextStyle bodyLargeDark = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.darkTextPrimary,
    height: 1.7,
  );

  static const TextStyle bodyMediumDark = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.darkTextSecondary,
    height: 1.6,
  );

  static const TextStyle bodySmallDark = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.darkTextMuted,
    height: 1.5,
  );

  // ══════════════════════════════════════════════════════
  // LIGHT THEME — Dark warm text on ivory
  // app_theme.dart expects: heading1, heading2, heading3,
  // bodyLarge, bodyMedium, bodySmall
  // ══════════════════════════════════════════════════════

  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.lightTextPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.lightTextPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.lightTextPrimary,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.lightTextPrimary,
    height: 1.7,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.lightTextSecondary,
    height: 1.6,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.lightTextMuted,
    height: 1.5,
  );

  // ══════════════════════════════════════════════════════
  // SHARED — Mode se independent
  // ══════════════════════════════════════════════════════

  /// Primary button — white text (dark mode gold button pe)
  static const TextStyle buttonLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
    height: 1.2,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    height: 1.2,
  );

  /// ALL CAPS label — "NEXT PRAYER", "TODAY"
  static const TextStyle label = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppColors.darkTextMuted,
    letterSpacing: 2.0,
    height: 1.2,
  );

  /// Gold accent text — prayer times, counts
  static const TextStyle goldText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.gold,
    height: 1.4,
  );

  /// Big gold number — counters, timers
  static const TextStyle goldLarge = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.gold,
    letterSpacing: -1.5,
    height: 1.1,
  );

  // ══════════════════════════════════════════════════════
  // SHORT ALIASES — Screens mein direct use ke liye
  // Default dark mode. Light mode mein .copyWith() karo.
  // ══════════════════════════════════════════════════════
  static const TextStyle h1 = heading1Dark;
  static const TextStyle h2 = heading2Dark;
  static const TextStyle h3 = heading3Dark;
  static const TextStyle body = bodyMediumDark;
}
