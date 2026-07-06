import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'text_styles.dart';

/// AppTheme — "Obsidian Gold"
///
/// DARK  = Pure obsidian black + molten gold glows
/// LIGHT = Warm ivory + charcoal + golden sun
///
/// main.dart mein:
///   MaterialApp(
///     theme:     AppTheme.lightTheme,
///     darkTheme: AppTheme.darkTheme,
///     themeMode: ThemeMode.system,
///   )
///
/// Widget mein theme detect karna:
///   AppTheme.isDark(context)       → bool
///   AppTheme.bgColor(context)      → Color
///   AppTheme.textColor(context)    → Color
///   AppTheme.cardColor(context)    → Color
///   AppTheme.borderColor(context)  → Color
class AppTheme {
  // ══════════════════════════════════════════════════════════════════════════
  // DARK THEME — Obsidian Black + Molten Gold
  // ══════════════════════════════════════════════════════════════════════════
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,

    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.darkBg,
      primaryContainer: AppColors.darkBgGold,
      onPrimaryContainer: AppColors.goldLight,
      secondary: AppColors.goldLight,
      onSecondary: AppColors.darkBg,
      surface: AppColors.darkBgCard,
      onSurface: AppColors.darkTextPrimary,
      surfaceContainerHighest: AppColors.darkBgCardUp,
      onSurfaceVariant: AppColors.darkTextSecondary,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorderGold,
      error: AppColors.error,
      onError: Colors.white,
      scrim: Colors.black87,
    ),

    scaffoldBackgroundColor: AppColors.darkBg,

    // ── AppBar ──────────────────────────────────────────────────────────
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBg,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.darkBg,
      ),
      iconTheme: IconThemeData(color: AppColors.gold, size: 22),
      actionsIconTheme: IconThemeData(color: AppColors.gold, size: 22),
      titleTextStyle: TextStyle(
        fontFamily: 'Amiri',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
        letterSpacing: 0.5,
      ),
    ),

    // ── Bottom Navigation ────────────────────────────────────────────────
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkBgCard,
      selectedItemColor: AppColors.gold,
      unselectedItemColor: AppColors.darkTextMuted,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      selectedLabelStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.gold,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 11,
        color: AppColors.darkTextMuted,
      ),
    ),

    // ── Navigation Bar (Material 3) ──────────────────────────────────────
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.darkBgCard,
      indicatorColor: AppColors.gold.withOpacity(0.15),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: AppColors.gold, size: 22);
        }
        return const IconThemeData(color: AppColors.darkTextMuted, size: 22);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.gold,
          );
        }
        return const TextStyle(
          fontSize: 11,
          color: AppColors.darkTextMuted,
        );
      }),
    ),

    // ── FAB ──────────────────────────────────────────────────────────────
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.darkBg,
      elevation: 6,
      shape: CircleBorder(),
    ),

    // ── Card ─────────────────────────────────────────────────────────────
    cardTheme: CardThemeData(
      color: AppColors.darkBgCard,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.darkBorder, width: 1),
      ),
      margin: const EdgeInsets.all(0),
    ),

    // ── Elevated Button ──────────────────────────────────────────────────
    // Dark mode mein: gold background, dark text — high contrast
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        textStyle: TextStyles.buttonMedium.copyWith(
          color: AppColors.darkBg,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    // ── Outlined Button ──────────────────────────────────────────────────
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.gold,
        side: const BorderSide(color: AppColors.darkBorderGold, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: TextStyles.buttonMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    // ── Text Button ──────────────────────────────────────────────────────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.gold,
        textStyle: TextStyles.buttonMedium,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    ),

    // ── Input Field ──────────────────────────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkBgCardUp,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.gold, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: const TextStyle(color: AppColors.darkTextMuted, fontSize: 14),
      prefixIconColor: AppColors.darkTextMuted,
      suffixIconColor: AppColors.darkTextMuted,
    ),

    // ── Typography ───────────────────────────────────────────────────────
    textTheme: const TextTheme(
      displayLarge: TextStyles.heading1Dark,
      displayMedium: TextStyles.heading2Dark,
      displaySmall: TextStyles.heading3Dark,
      bodyLarge: TextStyles.bodyLargeDark,
      bodyMedium: TextStyles.bodyMediumDark,
      bodySmall: TextStyles.bodySmallDark,
      labelLarge: TextStyles.buttonLarge,
      labelMedium: TextStyles.buttonMedium,
    ),

    // ── Divider ──────────────────────────────────────────────────────────
    dividerTheme: const DividerThemeData(
      color: AppColors.darkDivider,
      thickness: 1,
      space: 0,
    ),

    // ── Chip ─────────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.darkBgCardUp,
      selectedColor: AppColors.gold.withOpacity(0.15),
      disabledColor: AppColors.darkBgCard,
      labelStyle: TextStyles.bodySmallDark,
      side: const BorderSide(color: AppColors.darkBorder),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    // ── Switch ───────────────────────────────────────────────────────────
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.gold
              : AppColors.darkTextMuted),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.gold.withOpacity(0.3)
              : AppColors.darkBorder),
    ),

    // ── Progress Indicator ───────────────────────────────────────────────
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.gold,
      linearTrackColor: AppColors.darkBorder,
    ),

    // ── Slider ───────────────────────────────────────────────────────────
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.gold,
      inactiveTrackColor: AppColors.darkBorder,
      thumbColor: AppColors.gold,
      overlayColor: Color(0x22D4A843),
    ),

    // ── Bottom Sheet ─────────────────────────────────────────────────────
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkBgCard,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: AppColors.darkBorder,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),

    // ── Dialog ───────────────────────────────────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.darkBgCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.darkBorderGold),
      ),
      titleTextStyle: TextStyles.heading3Dark,
      contentTextStyle: TextStyles.bodyMediumDark,
    ),

    // ── Snack Bar ────────────────────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.darkBgCardUp,
      contentTextStyle: TextStyles.bodyMediumDark,
      actionTextColor: AppColors.gold,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      behavior: SnackBarBehavior.floating,
    ),

    // ── List Tile ────────────────────────────────────────────────────────
    listTileTheme: const ListTileThemeData(
      tileColor: Colors.transparent,
      selectedTileColor: AppColors.darkBgGold,
      iconColor: AppColors.darkTextMuted,
      textColor: AppColors.darkTextPrimary,
      subtitleTextStyle: TextStyles.bodySmallDark,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  // LIGHT THEME — Warm Ivory + Charcoal + Gold
  // ══════════════════════════════════════════════════════════════════════════
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,

    colorScheme: const ColorScheme.light(
      primary: AppColors.gold,
      onPrimary: AppColors.lightBg,
      primaryContainer: Color(0xFFF5E8C0),
      onPrimaryContainer: AppColors.goldDark,
      secondary: AppColors.lightTextSecondary,
      onSecondary: Colors.white,
      surface: AppColors.lightBgCard,
      onSurface: AppColors.lightTextPrimary,
      surfaceContainerHighest: AppColors.lightBgCardUp,
      onSurfaceVariant: AppColors.lightTextSecondary,
      outline: AppColors.lightBorder,
      error: AppColors.error,
      onError: Colors.white,
    ),

    scaffoldBackgroundColor: AppColors.lightBg,

    // ── AppBar ──────────────────────────────────────────────────────────
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.lightBgCard,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      shadowColor: AppColors.lightBorder,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.lightBg,
      ),
      iconTheme: IconThemeData(color: AppColors.goldDark, size: 22),
      actionsIconTheme: IconThemeData(color: AppColors.goldDark, size: 22),
      titleTextStyle: TextStyle(
        fontFamily: 'Amiri',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.lightTextPrimary,
        letterSpacing: 0.5,
      ),
    ),

    // ── Bottom Navigation ────────────────────────────────────────────────
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.lightBgCard,
      selectedItemColor: AppColors.goldDark,
      unselectedItemColor: AppColors.lightTextMuted,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      selectedLabelStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.goldDark,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 11,
        color: AppColors.lightTextMuted,
      ),
    ),

    // ── Navigation Bar ───────────────────────────────────────────────────
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.lightBgCard,
      indicatorColor: AppColors.gold.withOpacity(0.15),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: AppColors.goldDark, size: 22);
        }
        return const IconThemeData(color: AppColors.lightTextMuted, size: 22);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.goldDark,
          );
        }
        return const TextStyle(fontSize: 11, color: AppColors.lightTextMuted);
      }),
    ),

    // ── FAB ──────────────────────────────────────────────────────────────
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.lightBg,
      elevation: 4,
      shape: CircleBorder(),
    ),

    // ── Card ─────────────────────────────────────────────────────────────
    cardTheme: CardThemeData(
      color: AppColors.lightBgCard,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.lightBorder, width: 1),
      ),
      margin: const EdgeInsets.all(0),
    ),

    // ── Elevated Button ──────────────────────────────────────────────────
    // Light mode mein: dark charcoal background, warm white text
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.lightTextPrimary,
        foregroundColor: AppColors.lightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        textStyle: TextStyles.buttonMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    // ── Outlined Button ──────────────────────────────────────────────────
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.lightTextPrimary,
        side: const BorderSide(color: AppColors.lightBorder, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: TextStyles.buttonMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    // ── Text Button ──────────────────────────────────────────────────────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.goldDark,
        textStyle: TextStyles.buttonMedium,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    ),

    // ── Input Field ──────────────────────────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightBgCardUp,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.gold, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: const TextStyle(color: AppColors.lightTextMuted, fontSize: 14),
      prefixIconColor: AppColors.lightTextMuted,
      suffixIconColor: AppColors.lightTextMuted,
    ),

    // ── Typography ───────────────────────────────────────────────────────
    textTheme: const TextTheme(
      displayLarge: TextStyles.heading1,
      displayMedium: TextStyles.heading2,
      displaySmall: TextStyles.heading3,
      bodyLarge: TextStyles.bodyLarge,
      bodyMedium: TextStyles.bodyMedium,
      bodySmall: TextStyles.bodySmall,
      labelLarge: TextStyles.buttonLarge,
      labelMedium: TextStyles.buttonMedium,
    ),

    // ── Divider ──────────────────────────────────────────────────────────
    dividerTheme: const DividerThemeData(
      color: AppColors.lightDivider,
      thickness: 1,
      space: 0,
    ),

    // ── Chip ─────────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.lightBgCardUp,
      selectedColor: AppColors.gold.withOpacity(0.12),
      labelStyle: TextStyles.bodySmall,
      side: const BorderSide(color: AppColors.lightBorder),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),

    // ── Switch ───────────────────────────────────────────────────────────
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.gold
              : AppColors.lightTextMuted),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.gold.withOpacity(0.25)
              : AppColors.lightBorder),
    ),

    // ── Progress Indicator ───────────────────────────────────────────────
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.gold,
      linearTrackColor: AppColors.lightBorder,
    ),

    // ── Slider ───────────────────────────────────────────────────────────
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.gold,
      inactiveTrackColor: AppColors.lightBorder,
      thumbColor: AppColors.gold,
      overlayColor: Color(0x22D4A843),
    ),

    // ── Bottom Sheet ─────────────────────────────────────────────────────
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.lightBgCard,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: AppColors.lightBorder,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),

    // ── Dialog ───────────────────────────────────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.lightBgCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.lightBorder),
      ),
      titleTextStyle: TextStyles.heading3,
      contentTextStyle: TextStyles.bodyMedium,
    ),

    // ── Snack Bar ────────────────────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.lightTextPrimary,
      contentTextStyle: TextStyles.bodyMedium.copyWith(
        color: AppColors.lightBg,
      ),
      actionTextColor: AppColors.gold,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      behavior: SnackBarBehavior.floating,
    ),

    // ── List Tile ────────────────────────────────────────────────────────
    listTileTheme: const ListTileThemeData(
      tileColor: Colors.transparent,
      selectedTileColor: Color(0xFFF5E8C0),
      iconColor: AppColors.lightTextMuted,
      textColor: AppColors.lightTextPrimary,
      subtitleTextStyle: TextStyles.bodySmall,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  // HELPER METHODS — Widgets mein easy mode detection
  // ══════════════════════════════════════════════════════════════════════════

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bgColor(BuildContext context) =>
      isDark(context) ? AppColors.darkBg : AppColors.lightBg;

  static Color cardColor(BuildContext context) =>
      isDark(context) ? AppColors.darkBgCard : AppColors.lightBgCard;

  static Color textColor(BuildContext context) =>
      isDark(context) ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

  static Color subTextColor(BuildContext context) => isDark(context)
      ? AppColors.darkTextSecondary
      : AppColors.lightTextSecondary;

  static Color borderColor(BuildContext context) =>
      isDark(context) ? AppColors.darkBorder : AppColors.lightBorder;

  static Color mutedColor(BuildContext context) =>
      isDark(context) ? AppColors.darkTextMuted : AppColors.lightTextMuted;

  /// Gold — dono modes mein same rehta hai
  static const Color gold = AppColors.gold;
}
