import 'package:flutter/material.dart';
import 'theme_provider.dart';

class ThemeColors {
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgTertiary;
  final Color bubbleSent;
  final Color bubbleRecv;
  final Color accent;
  final Color accentDim;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color tickSent;
  final Color tickRead;
  final Color onlineGreen;
  final Color borderStrong;
  final Color borderSubtle;

  const ThemeColors({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgTertiary,
    required this.bubbleSent,
    required this.bubbleRecv,
    required this.accent,
    required this.accentDim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.tickSent,
    required this.tickRead,
    required this.onlineGreen,
    required this.borderStrong,
    required this.borderSubtle,
  });
}

// Preset theme configurations - comforting, organic, easy-on-the-eyes
const ThemeColors midnightColors = ThemeColors(
  bgPrimary: Color(0xFF0F0E13), // deep indigo-canvas
  bgSecondary: Color(0xFF16151E), // slate surface card
  bgTertiary: Color(0xFF201E2B), // input
  bubbleSent: Color(0xFF33314F), // soft dark indigo bubble
  bubbleRecv: Color(0xFF1D1B26), // soft charcoal bubble
  accent: Color(0xFF8A95FF), // calming lavender blue
  accentDim: Color(0xFF222442),
  textPrimary: Color(0xFFE8E9F3),
  textSecondary: Color(0xFF9EA3C0),
  textHint: Color(0xFF64688A),
  tickSent: Color(0xFF9EA3C0),
  tickRead: Color(0xFF8A95FF),
  onlineGreen: Color(0xFF4ADE80),
  borderStrong: Color(0xFF28263A),
  borderSubtle: Color(0xFF1C1A28),
);

const ThemeColors sepiaColors = ThemeColors(
  bgPrimary: Color(0xFFFAF6EE), // warm parchment
  bgSecondary: Color(0xFFF0EAE1), // soft cream card
  bgTertiary: Color(0xFFE6DCBE), // warm light cream
  bubbleSent: Color(0xFFE9DEC9), // warm light sepia bubble
  bubbleRecv: Color(0xFFFAF2E1), // soft parchment bubble
  accent: Color(0xFF8C6239), // comforting wood brown
  accentDim: Color(0xFFEDE3D4),
  textPrimary: Color(0xFF3C2F2F), // deep coffee brown
  textSecondary: Color(0xFF6D5C5C), // warm brown
  textHint: Color(0xFF9E8F8F),
  tickSent: Color(0xFF6D5C5C),
  tickRead: Color(0xFF8C6239),
  onlineGreen: Color(0xFF2E7D32),
  borderStrong: Color(0xFFDFD3C3),
  borderSubtle: Color(0xFFECE4DB),
);

const ThemeColors forestColors = ThemeColors(
  bgPrimary: Color(0xFF0A1311), // deep forest slate
  bgSecondary: Color(0xFF10201D), // pine card
  bgTertiary: Color(0xFF162B28), // deep sage input
  bubbleSent: Color(0xFF1B3B36), // pine green bubble
  bubbleRecv: Color(0xFF112321), // dark bubble
  accent: Color(0xFF72D6C9), // comforting soft mint-teal
  accentDim: Color(0xFF1C3A35),
  textPrimary: Color(0xFFE0EBE9),
  textSecondary: Color(0xFF8DA3A0),
  textHint: Color(0xFF5D7572),
  tickSent: Color(0xFF8DA3A0),
  tickRead: Color(0xFF72D6C9),
  onlineGreen: Color(0xFF4ADE80),
  borderStrong: Color(0xFF1C3330),
  borderSubtle: Color(0xFF11201D),
);

const ThemeColors lavenderColors = ThemeColors(
  bgPrimary: Color(0xFF15121B), // dark purple canvas
  bgSecondary: Color(0xFF1C1824), // deep plum card
  bgTertiary: Color(0xFF272133), // deep violet input
  bubbleSent: Color(0xFF3B2F4D), // medium lavender-gray bubble
  bubbleRecv: Color(0xFF221D2C), // charcoal bubble
  accent: Color(0xFFCBA6FF), // comforting light lavender
  accentDim: Color(0xFF2C2245),
  textPrimary: Color(0xFFEDE8F5),
  textSecondary: Color(0xFFADA0C2),
  textHint: Color(0xFF76698F),
  tickSent: Color(0xFFADA0C2),
  tickRead: Color(0xFFCBA6FF),
  onlineGreen: Color(0xFFCBA6FF),
  borderStrong: Color(0xFF2E263D),
  borderSubtle: Color(0xFF1D1826),
);

class AppTheme {
  static ThemeColors _currentColors = midnightColors;

  static void setTheme(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.midnight:
        _currentColors = midnightColors;
        break;
      case AppThemeMode.sepia:
        _currentColors = sepiaColors;
        break;
      case AppThemeMode.forest:
        _currentColors = forestColors;
        break;
      case AppThemeMode.lavender:
        _currentColors = lavenderColors;
        break;
    }
  }

  // Dynamic getters for colors
  static Color get bgPrimary => _currentColors.bgPrimary;
  static Color get bgSecondary => _currentColors.bgSecondary;
  static Color get bgTertiary => _currentColors.bgTertiary;
  static Color get bubbleSent => _currentColors.bubbleSent;
  static Color get bubbleRecv => _currentColors.bubbleRecv;
  static Color get accent => _currentColors.accent;
  static Color get accentDim => _currentColors.accentDim;
  static Color get textPrimary => _currentColors.textPrimary;
  static Color get textSecondary => _currentColors.textSecondary;
  static Color get textHint => _currentColors.textHint;
  static Color get tickSent => _currentColors.tickSent;
  static Color get tickRead => _currentColors.tickRead;
  static Color get onlineGreen => _currentColors.onlineGreen;
  static Color get borderStrong => _currentColors.borderStrong;
  static Color get borderSubtle => _currentColors.borderSubtle;

  // Dynamic text styles
  static TextStyle get displayLarge => TextStyle(
        fontFamily: 'Syne',
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -1.5,
        height: 1.0,
      );

  static TextStyle get senderName => TextStyle(
        fontFamily: 'Syne',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: accent,
        letterSpacing: 0.5,
      );

  static TextStyle get messageText => TextStyle(
        fontFamily: 'DMSans',
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: textPrimary,
        height: 1.45,
      );

  static TextStyle get timestamp => TextStyle(
        fontFamily: 'DMSans',
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        letterSpacing: 0.3,
      );

  static TextStyle get chatListName => TextStyle(
        fontFamily: 'Syne',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: -0.3,
      );

  static TextStyle get chatListPreview => TextStyle(
        fontFamily: 'DMSans',
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        height: 1.3,
      );

  static TextStyle get label => TextStyle(
        fontFamily: 'DMSans',
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: textSecondary,
        letterSpacing: 1.2,
      );

  static ThemeData getThemeData(AppThemeMode mode) {
    setTheme(mode);
    final colors = _currentColors;
    final isDark = mode != AppThemeMode.sepia;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: colors.bgPrimary,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: colors.accent,
              secondary: colors.accent,
              surface: colors.bgSecondary,
              error: const Color(0xFFCF6679),
            )
          : ColorScheme.light(
              primary: colors.accent,
              secondary: colors.accent,
              surface: colors.bgSecondary,
              error: const Color(0xFFB00020),
            ),
      textTheme: TextTheme(
        displayLarge: displayLarge,
        bodyLarge: messageText,
        bodyMedium: chatListPreview,
        labelSmall: label,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.bgTertiary,
        border: InputBorder.none,
        hintStyle: timestamp.copyWith(color: colors.textHint),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.bgSecondary,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
