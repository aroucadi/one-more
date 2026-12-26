import 'package:flutter/material.dart';

/// Inked Manga Design System Tokens and Theme.
///
/// Implements high-contrast monochromatic ink palette with selective
/// Shonen Flame and Push/Pull accents inspired by classic action manga.
class MangaTheme {
  MangaTheme._();

  // Ink Palette
  static const Color inkBlack = Color(0xFF0D0E15);
  static const Color inkDark = Color(0xFF12131A);
  static const Color inkCard = Color(0xFF1A1C26);
  static const Color inkCardBorder = Color(0xFF2E3144);
  static const Color inkMuted = Color(0xFF8B8FA3);
  static const Color inkWhite = Color(0xFFFFFFFF);
  static const Color inkPaper = Color(0xFFF4F4F6);

  // Flame Accents (Never Miss Twice)
  static const Color flameLit = Color(0xFFFF4D00);
  static const Color flameGold = Color(0xFFFFC93C);
  static const Color flameDimmed = Color(0xFFE08D28);
  static const Color flameUnlit = Color(0xFF4A4E63);

  // Movement Engine Accents
  static const Color pushAccent = Color(0xFFFF7A45);
  static const Color pushAccentMuted = Color(0xFF4D2415);
  static const Color pullAccent = Color(0xFF2EC4B6);
  static const Color pullAccentMuted = Color(0xFF0E3D39);

  // Boss & Limiter Break
  static const Color bossAccent = Color(0xFFE63946);
  static const Color bossBarBackground = Color(0xFF2D161A);
  static const Color limiterBreak = Color(0xFFFFD166);

  /// High-contrast Dark Manga ThemeData.
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: inkDark,
      primaryColor: flameLit,
      colorScheme: const ColorScheme.dark(
        primary: flameLit,
        secondary: flameGold,
        surface: inkCard,
        error: bossAccent,
        onPrimary: inkWhite,
        onSecondary: inkBlack,
        onSurface: inkWhite,
      ),
      cardTheme: CardThemeData(
        color: inkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: inkCardBorder, width: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: inkDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: inkWhite,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.0,
        ),
      ),
    );
  }

  /// Inked comic card decoration with sharp borders.
  static BoxDecoration get comicCardDecoration => BoxDecoration(
        color: inkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: inkCardBorder, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            offset: Offset(3, 4),
            blurRadius: 0,
          ),
        ],
      );

  /// Inked highlight card decoration for active streak or boss.
  static BoxDecoration comicHighlightDecoration({Color borderColor = flameLit}) =>
      BoxDecoration(
        color: inkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: borderColor.withAlpha(51),
            offset: const Offset(3, 4),
            blurRadius: 0,
          ),
        ],
      );
}
