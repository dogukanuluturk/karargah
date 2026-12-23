import 'package:flutter/material.dart';

class AppTheme {
  static const Color canvas = Color(0xFF0B1018);
  static const Color card = Color(0xFF111824);
  static const Color cardInner = Color(0xFF0F1622);
  static const Color border = Color(0xFF59606C);
  static const Color borderSubtle = Color(0xFF2A313E);
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldSoft = Color(0x1AD4AF37);
  static const Color positive = Color(0xFF21C45D);
  static const Color danger = Color(0xFFFF5451);
  static const Color dangerContainer = Color(0xFF68000A);
  static const Color info = Color(0xFF2DB7F2);
  static const Color warning = Color(0xFFEE9800);
  static const Color ally = Color(0xFF2DB7F2);
  static const Color textTitle = Color(0xFFDEE2EE);
  static const Color textSecondary = Color(0xFFA7ABB6);
  static const Color textMuted = Color(0xFF59606C);

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: canvas,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          onPrimary: canvas,
          secondary: positive,
          surface: card,
          onSurface: textTitle,
          outline: border,
          error: danger,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            color: textTitle,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          displayMedium: TextStyle(
            color: textTitle,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
          displaySmall: TextStyle(
            color: textTitle,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          headlineLarge: TextStyle(
            color: textTitle,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          headlineMedium: TextStyle(
            color: textTitle,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          headlineSmall: TextStyle(
            color: textTitle,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: TextStyle(
            color: textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
          titleMedium: TextStyle(
            color: textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
          titleSmall: TextStyle(
            color: textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
          ),
          bodyLarge: TextStyle(
            color: textTitle,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          bodyMedium: TextStyle(
            color: textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
          bodySmall: TextStyle(
            color: textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
          labelLarge: TextStyle(
            color: canvas,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
          labelMedium: TextStyle(
            color: textTitle,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          labelSmall: TextStyle(
            color: textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        cardTheme: CardThemeData(
          color: card,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: border, width: 1),
          ),
          margin: EdgeInsets.zero,
        ),
        dividerTheme: const DividerThemeData(
          color: border,
          thickness: 1,
          space: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardInner,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: gold, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          hintStyle: const TextStyle(color: textMuted, fontSize: 12),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: canvas,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: gold,
            side: const BorderSide(color: gold),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: gold,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        tooltipTheme: TooltipThemeData(
          decoration: BoxDecoration(
            color: cardInner,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(color: textTitle, fontSize: 11),
          padding: const EdgeInsets.all(8),
        ),
        popupMenuTheme: PopupMenuThemeData(
          color: card,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: border),
          ),
          textStyle: const TextStyle(color: textTitle, fontSize: 12),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: gold,
          linearTrackColor: border,
          circularTrackColor: border,
        ),
      );
}

extension ColorExt on Color {
  Color withOpacityPercent(int percent) => withValues(alpha: percent / 255);
}