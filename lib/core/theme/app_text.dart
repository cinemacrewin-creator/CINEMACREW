import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type system (from the poster): Oswald condensed caps-style headings,
/// Cormorant Garamond for the wide serif wordmark, Inter for UI text and
/// JetBrains Mono for metadata.
abstract final class AppText {
  static const display = 'Oswald';
  static const serif = 'CormorantGaramond';
  static const body = 'Inter';
  static const mono = 'JetBrainsMono';

  /// Condensed display headings (Oswald), slightly open tracking.
  static TextStyle heading(double size,
          {FontWeight weight = FontWeight.w600, Color color = AppColors.ink, double height = 1.2}) =>
      TextStyle(
        fontFamily: display,
        fontSize: size,
        fontWeight: weight.index > FontWeight.w700.index ? FontWeight.w700 : weight,
        letterSpacing: 0.01 * size,
        height: height,
        color: color,
      );

  /// Wide-tracked thin serif, like the poster's “C I N E M A ?” strip.
  static TextStyle wordmark(double size, {Color color = AppColors.ink, double tracking = 0.32}) => TextStyle(
        fontFamily: serif,
        fontSize: size,
        fontWeight: FontWeight.w500,
        letterSpacing: tracking * size,
        height: 1,
        color: color,
      );

  static TextStyle ui(double size,
          {FontWeight weight = FontWeight.w400, Color color = AppColors.ink, double height = 1.45}) =>
      TextStyle(fontFamily: body, fontSize: size, fontWeight: weight, height: height, color: color);

  /// Technical metadata: uppercase (apply .toUpperCase()), wide tracking (0.08em).
  static TextStyle tech(double size, {FontWeight weight = FontWeight.w500, Color color = AppColors.inkMuted}) =>
      TextStyle(
        fontFamily: mono,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: 0.08 * size,
        height: 1.3,
        color: color,
      );

  static TextTheme textTheme() => TextTheme(
        displayLarge: heading(40, weight: FontWeight.w800),
        displayMedium: heading(34, weight: FontWeight.w800),
        displaySmall: heading(28),
        headlineLarge: heading(26),
        headlineMedium: heading(22),
        headlineSmall: heading(20),
        titleLarge: heading(18),
        titleMedium: ui(16, weight: FontWeight.w600),
        titleSmall: ui(14, weight: FontWeight.w600),
        bodyLarge: ui(16),
        bodyMedium: ui(14),
        bodySmall: ui(12, color: AppColors.inkMuted),
        labelLarge: ui(14, weight: FontWeight.w600),
        labelMedium: ui(12, weight: FontWeight.w500),
        labelSmall: tech(10),
      );
}
