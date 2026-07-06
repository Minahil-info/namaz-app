import 'package:flutter/material.dart';

/// AppColors — "Obsidian Gold" Theme
///
/// DARK  = Obsidian black + molten gold — Kaaba ki tarah simple, powerful
/// LIGHT = Warm ivory + charcoal + gold — Subah ki roshni on parchment
///
/// GOLD har jagah same rehta hai — dono modes ki identity yahi hai.
class AppColors {
  AppColors._();

  // ══════════════════════════════════════════════════════
  // GOLD — App ki soul — dono modes mein same
  // ══════════════════════════════════════════════════════
  static const Color gold = Color(0xFFD4A843); // Molten gold — primary accent
  static const Color goldLight = Color(0xFFECC96A); // Pale gold — subtle glows
  static const Color goldDark = Color(0xFFA07C28); // Deep gold — pressed states
  static const Color goldMuted =
      Color(0xFF7A5C1E); // Very muted gold — dividers

  // ══════════════════════════════════════════════════════
  // DARK MODE — Obsidian Black
  // ══════════════════════════════════════════════════════
  static const Color darkBg = Color(0xFF080808); // Pure obsidian
  static const Color darkBgCard = Color(0xFF111111); // Cards
  static const Color darkBgCardUp = Color(0xFF1A1A1A); // Elevated cards
  static const Color darkBgSurface = Color(0xFF222222); // Modals, sheets
  static const Color darkBgGold = Color(0xFF1C1608); // Gold-tinted surface

  static const Color darkTextPrimary = Color(0xFFF5F0E8); // Warm white
  static const Color darkTextSecondary = Color(0xFFAA9E88); // Muted warm
  static const Color darkTextMuted = Color(0xFF5A5048); // Very muted

  static const Color darkBorder = Color(0xFF242424); // Subtle border
  static const Color darkDivider = Color(0xFF1C1C1C); // Section divider
  static const Color darkBorderGold = Color(0xFF3A2E18); // Gold-tinted border

  // ══════════════════════════════════════════════════════
  // LIGHT MODE — Warm Ivory
  // ══════════════════════════════════════════════════════
  static const Color lightBg =
      Color(0xFFF8F4EE); // Warm ivory — not harsh white
  static const Color lightBgCard = Color(0xFFFFFFFF); // Pure white cards
  static const Color lightBgCardUp = Color(0xFFF2EDE4); // Slightly warm
  static const Color lightBgSurface = Color(0xFFEDE6D8); // Warm surface

  static const Color lightTextPrimary = Color(0xFF1A1408); // Near-black warm
  static const Color lightTextSecondary = Color(0xFF4A3C28); // Brown-dark
  static const Color lightTextMuted = Color(0xFF8A7860); // Warm muted

  static const Color lightBorder = Color(0xFFE0D8C8); // Warm beige border
  static const Color lightDivider = Color(0xFFD8CEB8); // Slightly darker

  // ══════════════════════════════════════════════════════
  // PRAYER COLORS — same in both modes
  // ══════════════════════════════════════════════════════
  static const Color fajr = Color(0xFF5580A8); // Pre-dawn blue
  static const Color dhuhr =
      Color(0xFFD4A843); // Gold — midday sun (reuses gold)
  static const Color asr = Color(0xFF4A9070); // Teal — afternoon
  static const Color maghrib = Color(0xFFCC6040); // Warm orange — sunset
  static const Color isha = Color(0xFF7060A8); // Indigo — night

  // ══════════════════════════════════════════════════════
  // STATUS
  // ══════════════════════════════════════════════════════
  static const Color success = Color(0xFF4A9870);
  static const Color warning = Color(0xFFD4A843); // Reuses gold
  static const Color error = Color(0xFFCC5050);

  // ══════════════════════════════════════════════════════
  // ALIASES — Backward compatibility ke liye
  // ══════════════════════════════════════════════════════
  static const Color bgDark = darkBg;
  static const Color bgCard = darkBgCard;
  static const Color bgCardLight = darkBgCardUp;
  static const Color bgSurface = darkBgSurface;
  static const Color textPrimary = darkTextPrimary;
  static const Color textSecondary = darkTextSecondary;
  static const Color textMuted = darkTextMuted;
  static const Color border = darkBorder;
  static const Color divider = darkDivider;
  static const Color backgroundLight = lightBg;
  static const Color backgroundDark = darkBg;
  static const Color cardLight = lightBgCard;
  static const Color cardDark = darkBgCard;
  static const Color textLight = lightTextMuted;
  static const Color borderLight = lightBorder;
  static const Color borderDark = darkBorder;
  static const Color primaryBlue = Color(0xFF2A2010); // Kept for compatibility
  static const Color primaryBlueDark = Color(0xFF1A1408);
  static const Color primaryBlueLight = Color(0xFF3A3020);
}
