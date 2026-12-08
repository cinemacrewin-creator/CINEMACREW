import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/motion.dart';
import '../core/routes.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../state/app_scope.dart';
import '../widgets/brand.dart';
import '../widgets/buttons.dart';
import '../widgets/cinema_props.dart';

/// Welcome ("Get Started") screen.
///
/// Top: hand-drawn cinema props on poster mustard, each animated — a
/// clapperboard that claps, a spinning film reel, a movie camera with turning
/// reels, popcorn that pops, a megaphone with pulsing sound waves, a swaying
/// ticket, floating 3D glasses, a running film strip, twinkling stars and a
/// sweeping spotlight. No photography.
/// Bottom: paper card with the torn-paper wordmark and sign-in actions.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();

  /// Drives everything that loops (wall scroll, reel spin, spotlight, clap).
  late final _loop = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  double _introAt(double start, double len, {Curve curve = Motion.ease}) =>
      curve.transform(((_intro.value - start) / len).clamp(0.0, 1.0));

  Future<void> _enterAsGuest() async {
    final state = context.readState;
    if (!state.isLoaded) await state.load();
    if (mounted) Routes.goHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final heroH = size.height * 0.50;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.ivory,
        body: Stack(fit: StackFit.expand, children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF7F4EC), AppColors.ivory, Color(0xFFE6DCC8)],
              ),
            ),
          ),
          // ---------------------------------------------------------- hero
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroH + 40,
            child: AnimatedBuilder(
              animation: Listenable.merge([_intro, _loop]),
              builder: (context, _) {
                final t = _loop.value;
                return Stack(clipBehavior: Clip.hardEdge, children: [
                  // Film strip running diagonally behind everything
                  Positioned(
                    left: -size.width * 0.2,
                    top: heroH * 0.50,
                    child: Opacity(
                      opacity: _introAt(0, 0.5),
                      child: Transform.rotate(
                        angle: -0.16,
                        child: FilmStripProp(width: size.width * 1.4, height: 56, t: t),
                      ),
                    ),
                  ),
                  // Sweeping spotlight
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _SpotlightPainter(math.sin(2 * math.pi * t * 3))),
                    ),
                  ),
                  ..._props(size, heroH, pad.top, t),
                ]);
              },
            ),
          ),
          // ---------------------------------------------------------- card
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedBuilder(
              animation: _intro,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, 60 * (1 - _introAt(0.15, 0.5))),
                child: child,
              ),
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  padding: EdgeInsets.fromLTRB(16, 46, 16, pad.bottom + 14),
                  decoration: const BoxDecoration(
                    gradient: AppColors.navyGradient,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: [BoxShadow(color: Color(0x40182638), blurRadius: 24, offset: Offset(0, -4))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text('Every Talent\nDeserves a Platform.', style: AppText.heading(32, weight: FontWeight.w700, height: 1.1, color: AppColors.ivory)),
                    const SizedBox(height: 10),
                    Text(
                      'Discover and showcase actors, directors, cinematographers and every craft that brings a film to life.',
                      style: AppText.ui(14.5, color: const Color(0xFFC9CED6)),
                    ),
                    const SizedBox(height: 22),
                    GoldButton(label: 'Get Started', icon: Icons.arrow_forward_rounded, onPressed: _enterAsGuest),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: OutlineAction(
                          label: 'Login',
                          color: AppColors.ivory,
                          borderColor: const Color(0x66F2EEE5),
                          background: Colors.transparent,
                          onPressed: () => Routes.openLogin(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlineAction(
                          label: 'Register',
                          color: AppColors.ivory,
                          borderColor: const Color(0x66F2EEE5),
                          background: Colors.transparent,
                          onPressed: () => Routes.openRegister(context),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    Center(
                      child: Pressable(
                        onTap: () => Routes.openAdminLogin(context),
                        borderRadius: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0x1AF2EEE5), borderRadius: BorderRadius.circular(20)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.admin_panel_settings_outlined, size: 16, color: AppColors.gold),
                            const SizedBox(width: 8),
                            Text('ADMIN LOGIN', style: AppText.tech(11, color: AppColors.ivory, weight: FontWeight.w700)),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_right, size: 16, color: Color(0xFFC9CED6)),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
                // Torn-paper wordmark straddling the card edge.
                Positioned(
                  top: -24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Transform.rotate(
                      angle: -0.025,
                      child: AnimatedBuilder(
                        animation: _intro,
                        builder: (_, child) => Opacity(
                          opacity: _introAt(0.5, 0.2),
                          child: Transform.scale(scale: 0.7 + 0.3 * _introAt(0.5, 0.35, curve: Curves.easeOutBack), child: child),
                        ),
                        child: const Wordmark(size: 18, large: true),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  /// Places every prop with its own entrance, bob and motion.
  List<Widget> _props(Size size, double heroH, double top, double t) {
    final w = size.width;
    Widget place(int i, double x, double y, double tilt, Widget child, {double bob = 6}) {
      final phase = i * 0.17;
      final appear = _introAt(0.08 * i, 0.35, curve: Curves.easeOutBack);
      return Positioned(
        left: x * w,
        top: top + y * heroH + bob * math.sin(2 * math.pi * (t * 6 + phase)),
        child: Opacity(
          opacity: appear.clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: tilt + 0.04 * math.sin(2 * math.pi * (t * 3 + phase)),
            child: Transform.scale(scale: appear, child: child),
          ),
        ),
      );
    }

    Widget word(String text, double x, double y, double phase) => Positioned(
          left: x * w,
          top: top + y * heroH + 4 * math.sin(2 * math.pi * (t * 4 + phase)),
          child: Opacity(
            opacity: _introAt(0.6, 0.3) * (0.7 + 0.3 * math.sin(2 * math.pi * (t * 8 + phase))),
            child: Text(text,
                style: AppText.heading(16, weight: FontWeight.w600, color: const Color(0x8C18263A)).copyWith(letterSpacing: 16 * 0.16)),
          ),
        );

    return [
      word('LIGHTS', 0.44, 0.02, 0.1),
      word('CUT', 0.86, 0.34, 0.5),
      word('ACTION', 0.06, 0.40, 0.8),
      place(0, 0.04, 0.06, -0.08, MovieCameraProp(width: w * 0.34, t: t * 6)),
      place(1, 0.70, 0.02, 0, FilmReelProp(width: w * 0.28, t: t * 4)),
      place(2, 0.53, 0.12, 0, TwinkleStar(size: 24, t: t * 7, color: AppColors.gold)),
      place(3, 0.36, 0.28, -0.08, Clapperboard(width: w * 0.30, open: _clapCycle(t))),
      place(4, 0.04, 0.54, -0.22, TicketProp(width: w * 0.28)),
      place(5, 0.68, 0.46, -0.18, MegaphoneProp(width: w * 0.30, t: t * 6)),
      place(6, 0.34, 0.64, 0.05, PopcornProp(width: w * 0.22, t: t * 5)),
      place(7, 0.64, 0.80, 0.12, Glasses3DProp(width: w * 0.26)),
      place(8, 0.88, 0.70, 0, TwinkleStar(size: 18, t: t * 9 + 0.3, color: AppColors.gold)),
      place(9, 0.12, 0.86, 0, TwinkleStar(size: 16, t: t * 8 + 0.6, color: AppColors.ink)),
    ];
  }

  /// Clapper stick: open ~1.6 s, snap shut, rest — 8 claps per 24 s loop.
  static double _clapCycle(double t) {
    final p = (t * 8) % 1; // 0–1 within one 3 s cycle
    if (p < 0.15) return Curves.easeOut.transform(p / 0.15); // raise
    if (p < 0.55) return 1; // hold open
    if (p < 0.62) return 1 - Curves.easeIn.transform((p - 0.55) / 0.07); // snap
    return 0; // rest shut
  }
}

/// Soft cone of light sweeping across the hero.
class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter(this.swing);
  final double swing; // -1 … 1

  @override
  void paint(Canvas canvas, Size s) {
    final origin = Offset(s.width * 0.15, -20);
    final angle = 0.95 + 0.35 * swing; // radians from +x axis, pointing down-right
    const spread = 0.20;
    final len = s.height * 1.4;
    Offset at(double a) => origin + Offset(math.cos(a), math.sin(a)) * len;
    final path = Path()
      ..moveTo(origin.dx, origin.dy)
      ..lineTo(at(angle - spread).dx, at(angle - spread).dy)
      ..lineTo(at(angle + spread).dx, at(angle + spread).dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: Alignment((origin.dx / s.width) * 2 - 1, -1),
          radius: 1.3,
          colors: const [Color(0x55B38A42), Color(0x1FB38A42), Color(0x00B38A42)],
          stops: const [0, 0.5, 1],
        ).createShader(Offset.zero & s)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) => old.swing != swing;
}
