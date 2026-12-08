import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/motion.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../state/app_scope.dart';
import '../widgets/brand.dart';
import 'welcome_screen.dart';

/// Animated splash on the poster's mustard. A clapperboard claps 3 times —
/// LIGHTS, CAMERA, ACTION — and every clap slaps down a torn-paper "CINEMA"
/// strip (with a haptic hit), then the name CINEMACREW appears, while film
/// icons pop up all over the screen. Then the tagline appears and the app
/// moves on to Welcome once mock data has loaded.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 3600);

  /// Normalised moment each clap snaps shut.
  static const _snaps = [0.17, 0.39, 0.61];

  /// Collage tilt for each strip (radians).
  static const _tilts = [-0.035, 0.025, -0.015];

  static const _cues = ['LIGHTS', 'CAMERA', 'ACTION'];

  /// Cinema icons scattered around the edges: (icon, x, y, size, tilt, clap
  /// that reveals it, white?). x/y are fractions of the screen.
  static const _icons = <(IconData, double, double, double, double, int, bool)>[
    (Icons.lightbulb_outline_rounded, 0.08, 0.07, 34, -0.3, 0, true),
    (Icons.wb_incandescent_outlined, 0.80, 0.09, 30, 0.4, 0, false),
    (Icons.star_rounded, 0.45, 0.05, 22, 0.2, 0, true),
    (Icons.highlight_rounded, 0.88, 0.30, 32, 0.6, 0, true),
    (Icons.flare_rounded, 0.05, 0.33, 26, 0, 0, false),
    (Icons.star_border_rounded, 0.70, 0.20, 20, -0.2, 0, false),
    (Icons.videocam_rounded, 0.10, 0.20, 34, -0.15, 1, false),
    (Icons.camera_roll_outlined, 0.84, 0.47, 34, 0.25, 1, false),
    (Icons.photo_camera_outlined, 0.06, 0.52, 30, 0.2, 1, true),
    (Icons.movie_creation_outlined, 0.86, 0.64, 30, -0.2, 1, true),
    (Icons.mic_none_rounded, 0.22, 0.10, 26, 0.3, 1, false),
    (Icons.live_tv_rounded, 0.62, 0.08, 26, -0.25, 1, false),
    (Icons.campaign_outlined, 0.06, 0.79, 34, -0.2, 2, false),
    (Icons.local_movies_outlined, 0.80, 0.80, 30, 0.3, 2, false),
    (Icons.confirmation_number_outlined, 0.15, 0.85, 30, 0.35, 2, true),
    (Icons.theaters_rounded, 0.60, 0.90, 28, -0.1, 2, true),
    (Icons.music_note_rounded, 0.36, 0.92, 24, 0.2, 2, false),
    (Icons.slow_motion_video_rounded, 0.90, 0.92, 24, 0, 2, true),
  ];

  late final _c = AnimationController(vsync: this, duration: _total);
  int _hapticsFired = 0;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (_hapticsFired < _snaps.length && _c.value >= _snaps[_hapticsFired]) {
        _hapticsFired++;
        HapticFeedback.heavyImpact();
      }
    });
    _run();
  }

  Future<void> _run() async {
    final state = context.readState;
    await Future.wait([_c.forward(), state.load()]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: Motion.slow,
      pageBuilder: (_, _, _) => const WelcomeScreen(),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Motion.ease), child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _seg(double a, double b, {Curve curve = Motion.ease}) => curve.transform(((_c.value - a) / (b - a)).clamp(0.0, 1.0));

  /// Stick position: raise over ~180ms, hold, snap shut over ~140ms.
  double _open() {
    for (final s in _snaps) {
      final open = _seg(s - 0.11, s - 0.06);
      final close = _seg(s - 0.04, s, curve: Curves.easeIn);
      if (_c.value < s) return (open - close).clamp(0.0, 1.0);
    }
    return 0;
  }

  int get _takes => _snaps.where((s) => _c.value >= s).length;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.brand,
          body: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final takes = _takes;
              final jolt = takes == 0 ? 0.0 : 5 * (1 - _seg(_snaps[takes - 1], _snaps[takes - 1] + 0.05));
              final tag = _seg(0.72, 0.85);
              final line = _seg(0.62, 0.98, curve: Curves.easeInOut);
              final intro = _seg(0.0, 0.08);

              final drift = 2 * math.pi * _c.value;
              final size = MediaQuery.sizeOf(context);
              return Stack(children: [
                const Positioned.fill(
                  child: DecoratedBox(decoration: BoxDecoration(gradient: AppColors.navyGradient)),
                ),
                // Scattered cinema icons — each batch pops in with its clap.
                for (final (icon, x, y, px, tilt, clap, white) in _icons)
                  Builder(builder: (_) {
                    final pop = takes > clap ? _seg(_snaps[clap], _snaps[clap] + 0.08, curve: Curves.easeOutBack) : 0.0;
                    return Positioned(
                      left: x * size.width,
                      top: y * size.height + 4 * math.sin(drift * 2 + x * 9),
                      child: Opacity(
                        opacity: pop.clamp(0.0, 1.0) * 0.9,
                        child: Transform.rotate(
                          angle: tilt + 0.08 * math.sin(drift * 1.5 + y * 7),
                          child: Transform.scale(
                            scale: pop,
                            child: Icon(icon, size: px * 1.35, color: white ? AppColors.ivory : AppColors.gold),
                          ),
                        ),
                      ),
                    );
                  }),
                Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Opacity(
                      opacity: intro,
                      child: Transform.translate(
                        offset: Offset(0, jolt + 12 * (1 - intro)),
                        child: Clapperboard(width: 150, open: _open()),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 26,
                      child: takes == 0
                          ? null
                          : Transform.scale(
                              scale: 1.4 - 0.4 * _seg(_snaps[takes - 1], _snaps[takes - 1] + 0.06, curve: Curves.easeOutBack),
                              child: Text(
                                _cues[takes - 1],
                                style: AppText.heading(20, weight: FontWeight.w700, color: AppColors.gold).copyWith(letterSpacing: 20 * 0.2),
                              ),
                            ),
                    ),
                    const SizedBox(height: 18),
                    // One torn "CINEMA" strip per clap, stamped in.
                    SizedBox(
                      height: 3 * 58,
                      child: Column(children: [
                        for (var i = 0; i < takes; i++)
                          Builder(builder: (_) {
                            final t = _seg(_snaps[i], _snaps[i] + 0.07, curve: Curves.easeOutBack);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Opacity(
                                opacity: _seg(_snaps[i], _snaps[i] + 0.03),
                                child: Transform.rotate(
                                  angle: _tilts[i],
                                  child: Transform.scale(
                                    scale: 1.5 - 0.5 * t,
                                    child: TornPaper(
                                      seed: i + 3,
                                      padding: const EdgeInsets.fromLTRB(22, 9, 14, 9),
                                      child: Text('CINEMA', style: AppText.wordmark(30)),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    // The full name lands after the third clap.
                    Opacity(
                      opacity: tag,
                      child: Transform.scale(
                        scale: 0.85 + 0.15 * tag,
                        child: Text(
                          'CINEMACREW',
                          style: AppText.heading(30, weight: FontWeight.w700, color: AppColors.gold).copyWith(letterSpacing: 30 * 0.12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Opacity(
                      opacity: tag,
                      child: Text(
                        'EVERY TALENT DESERVES A PLATFORM',
                        style: AppText.heading(15, weight: FontWeight.w600, color: AppColors.ivory).copyWith(letterSpacing: 15 * 0.16),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: 120,
                      height: 3,
                      decoration: BoxDecoration(color: const Color(0x44FFFFFF), borderRadius: BorderRadius.circular(2)),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: line,
                        child: Container(
                          decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                    ),
                  ]),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.paddingOf(context).bottom + 24,
                  child: Opacity(
                    opacity: tag,
                    child: Text('DEMO BUILD', textAlign: TextAlign.center, style: AppText.tech(10, color: const Color(0xB3FFFFFF))),
                  ),
                ),
              ]);
            },
          ),
        ),
      );
}
