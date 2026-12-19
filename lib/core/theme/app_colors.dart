import 'package:flutter/material.dart';

/// "Poster Yellow" colour system.
///
///   Yellow   #EB9A0A — buttons, active nav pill, badges; splash & icon canvas
///   Charcoal #1A1A1A — text
///   Cream    #FBF6EC — app canvas inside; white cards and inputs on top
///
/// Rules:
/// * [brand] yellow is a FILL colour (buttons, active nav pill, badges)
///   with charcoal on top. For yellow-ish text on cream use [brandText].

/// * Anything placed over photography uses the `onMedia*` tokens and the
///   dark [shade] scrim, regardless of the app theme.
abstract final class AppColors {
  // Brand palette (raw)
  static const ivory = Color(0xFFFFF8EC); // cream (light-on-dark text)
  static const navy = Color(0xFF1A1A1A); // charcoal
  static const gold = Color(0xFFEB9A0A);

  // Surfaces
  static const bg = Color(0xFFFBF6EC); // canvas — warm cream
  static const surface = Color(0xFFFFFFFF); // cards & inputs
  static const surfaceAlt = Color(0xFFF3EADB); // tags, chips, pressed fills
  static const border = Color(0xFFEADFCB); // hairlines

  // Ink (charcoal family)
  static const ink = navy; // primary text
  static const inkMuted = Color(0xFF6B6459); // secondary text
  static const inkFaint = Color(0xFFA39C90); // placeholders, chevrons

  // Brand — yellow
  static const brand = gold; // CTA fill (charcoal text on top)
  static const accent = Color(0xFFF5C15A); // light gold: gradients, text over photos
  static const brandDeep = Color(0xFF8A5300); // badges, icons
  static const brandText = Color(0xFF8A5300); // yellow-brown text on cream
  static const brandTint = Color(0xFFFFEBC4); // pale gold container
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

  /// Brushed yellow — primary buttons (charcoal label).
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFA81A), gold, Color(0xFFE08600)],
  );

  /// Charcoal — dark hero surfaces.
  static const navyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2A2A2A), navy, Color(0xFF0D0D0D)],
  );

  /// Bottom-to-top scrim so white type sits cleanly on photography.
  static const imageScrim = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xE60A0A0C), Color(0x800A0A0C), Color(0x000A0A0C)],
    stops: [0, 0.38, 0.75],
  );

  static List<BoxShadow> get softShadow => const [
        BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 4)),
      ];
}
