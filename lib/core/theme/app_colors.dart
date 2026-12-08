import 'package:flutter/material.dart';

/// "Royal Ivory" colour system.
///
///   Ivory #F2EEE5 — canvas and paper surfaces
///   Navy  #18263A — text, dark surfaces (splash, cards on dark), navigation
///   Gold  #B38A42 — primary actions, active states, badges, highlights
///
/// Rules:
/// * [brand] gold is a FILL colour (buttons, active nav pill, badges) with
///   navy on top. For gold text on ivory use [brandText] (AA contrast).
/// * Anything placed over photography uses the `onMedia*` tokens and the
///   dark [shade] scrim, regardless of the app theme.
abstract final class AppColors {
  // Brand palette (raw)
  static const ivory = Color(0xFFF2EEE5);
  static const navy = Color(0xFF18263A);
  static const gold = Color(0xFFB38A42);

  // Surfaces
  static const bg = ivory; // canvas
  static const surface = Color(0xFFFBF9F4); // cards & inputs (lighter ivory)
  static const surfaceAlt = Color(0xFFE9E3D6); // tags, chips, pressed fills
  static const border = Color(0xFFDDD5C4); // hairlines

  // Ink (navy family)
  static const ink = navy; // primary text
  static const inkMuted = Color(0xFF5C6575); // secondary text
  static const inkFaint = Color(0xFF9A9FA6); // placeholders, chevrons

  // Brand — gold
  static const brand = gold; // CTA fill (navy text on top)
  static const accent = Color(0xFFD9B878); // light gold: gradients, text over photos
  static const brandDeep = gold; // badges, icons on ivory
  static const brandText = Color(0xFF7F6125); // gold text on ivory (≥4.5:1)
  static const brandTint = Color(0xFFECE0C6); // pale gold container
  static const onBrand = navy;

  // Pastel icon containers (quick actions, type chips)
  static const tintBlue = Color(0xFFE3E8F0);
  static const tintGreen = Color(0xFFE4EDE4);
  static const tintRose = Color(0xFFF3E3DF);
  static const tintViolet = Color(0xFFE8E4EE);
  static const inkBlue = Color(0xFF24456E);
  static const inkGreen = Color(0xFF2E6B45);
  static const inkRose = Color(0xFF9A3B2E);
  static const inkViolet = Color(0xFF4F3F7A);

  // Status
  static const success = Color(0xFF2E7D4F);
  static const danger = Color(0xFFB3261E);
  static const warning = Color(0xFFA8740E);

  // Media overlays (photos, showreel player, photo viewer)
  static const shade = Color(0xFF0A0A0C);
  static const onMedia = Color(0xFFFFFFFF);
  static const onMediaMuted = Color(0xCCFFFFFF);
  static const mediaBorder = Color(0x33FFFFFF);

  /// Brushed gold — primary buttons.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC9A25A), gold, Color(0xFF9A7535)],
  );

  /// Deep navy — splash, sign-in card, dark hero surfaces.
  static const navyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF22344F), navy, Color(0xFF101B2B)],
  );

  /// Bottom-to-top scrim so white type sits cleanly on photography.
  static const imageScrim = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xE60A0A0C), Color(0x800A0A0C), Color(0x000A0A0C)],
    stops: [0, 0.38, 0.75],
  );

  static List<BoxShadow> get softShadow => const [
        BoxShadow(color: Color(0x14182638), blurRadius: 16, offset: Offset(0, 4)),
      ];
}
