import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';

/// The app icon artwork (cropped from the client's poster) as a rounded tile.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 44});
  final double size;

  static const asset = 'assets/branding/logo_square.png';

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Image.asset(asset, width: size, height: size, fit: BoxFit.cover, cacheWidth: (size * 3).round()),
      );
}

/// White torn-paper strip — the poster's "CINEMA?" label treatment.
class TornPaper extends StatelessWidget {
  const TornPaper({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(18, 12, 18, 12), this.seed = 1});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final int seed;

  @override
  Widget build(BuildContext context) => PhysicalShape(
        clipper: _TornClipper(seed),
        color: Colors.white,
        elevation: 2,
        shadowColor: const Color(0x55000000),
        child: Padding(padding: padding, child: child),
      );
}

class _TornClipper extends CustomClipper<Path> {
  _TornClipper(this.seed);
  final int seed;

  @override
  Path getClip(Size s) {
    final r = math.Random(seed);
    const step = 7.0;
    final p = Path()..moveTo(0, r.nextDouble() * 4);
    for (var x = step; x < s.width; x += step) {
      p.lineTo(x, r.nextDouble() * 5);
    }
    p.lineTo(s.width, r.nextDouble() * 4);
    p.lineTo(s.width - r.nextDouble() * 3, s.height * 0.5);
    p.lineTo(s.width, s.height - r.nextDouble() * 4);
    for (var x = s.width - step; x > 0; x -= step) {
      p.lineTo(x, s.height - r.nextDouble() * 5);
    }
    p.lineTo(0, s.height - r.nextDouble() * 4);
    p.lineTo(r.nextDouble() * 3, s.height * 0.5);
    return p..close();
  }

  @override
  bool shouldReclip(_TornClipper old) => old.seed != seed;
}

/// "CINEMACINEMA" lockup: icon + condensed caps (compact headers),
/// or the torn-paper serif treatment ([large]).
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 18, this.onMedia = false, this.large = false});
  final double size;
  final bool onMedia;
  final bool large;

  @override
  Widget build(BuildContext context) {
    if (large) {
      return TornPaper(
        child: Text('CINEMACINEMA', style: AppText.wordmark(size, tracking: 0.18)),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      BrandMark(size: size * 2),
      SizedBox(width: size * 0.6),
      Flexible(
        child: Text(
          'CINEMACINEMA',
          overflow: TextOverflow.ellipsis,
          style: AppText.heading(size, weight: FontWeight.w700, color: onMedia ? AppColors.onMedia : AppColors.ink)
              .copyWith(letterSpacing: size * 0.08),
        ),
      ),
    ]);
  }
}

/// Black clapperboard (slate + hinged striped stick), as on the poster.
/// [open] 0 = shut, 1 = stick raised ~28°.
class Clapperboard extends StatelessWidget {
  const Clapperboard({super.key, this.width = 150, this.open = 0});
  final double width;
  final double open;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * 0.95,
        child: CustomPaint(painter: _ClapperboardPainter(open)),
      );
}

class _ClapperboardPainter extends CustomPainter {
  _ClapperboardPainter(this.open);
  final double open;

  static const _black = Color(0xFF141414);
  static final _outline = Paint()
    ..color = AppColors.gold
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;

  void _stripes(Canvas c, Rect r) {
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), Paint()..color = _black);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), _outline);
    final white = Paint()..color = AppColors.ivory;
    final step = r.width / 6;
    c.save();
    c.clipRect(r.deflate(1.5));
    for (var i = -1; i < 8; i++) {
      final x = r.left + i * step;
      c.drawPath(
        Path()
          ..moveTo(x, r.bottom)
          ..lineTo(x + step * 0.5, r.bottom)
          ..lineTo(x + step * 0.5 + r.height * 0.8, r.top)
          ..lineTo(x + r.height * 0.8, r.top)
          ..close(),
        white,
      );
    }
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final stickH = w * 0.14;
    final boardTop = stickH * 2 + 2;
    final board = Rect.fromLTWH(0, boardTop, w, s.height - boardTop);

    // Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(board.shift(const Offset(0, 4)), const Radius.circular(6)),
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    // Slate
    canvas.drawRRect(RRect.fromRectAndRadius(board, const Radius.circular(6)), Paint()..color = _black);
    canvas.drawRRect(RRect.fromRectAndRadius(board, const Radius.circular(6)), _outline);
    // Fixed striped bar on top of the slate
    _stripes(canvas, Rect.fromLTWH(0, boardTop - stickH, w, stickH));
    // Chalk lines + labels
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 1.2;
    final pad = w * 0.06;
    for (final r in const [0.30, 0.52, 0.70, 0.86]) {
      final y = board.top + board.height * r;
      canvas.drawLine(Offset(pad, y), Offset(w - pad, y), line);
    }
    final midTop = board.top + board.height * 0.30, midBot = board.top + board.height * 0.52;
    canvas.drawLine(Offset(w * 0.38, midTop), Offset(w * 0.38, midBot), line);
    canvas.drawLine(Offset(w * 0.68, midTop), Offset(w * 0.68, midBot), line);
    void label(String t, double x, double y, double size) {
      final tp = TextPainter(
        text: TextSpan(
          text: t,
          style: TextStyle(fontFamily: AppText.display, fontSize: size, color: Colors.white, letterSpacing: size * 0.08),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x, y));
    }

    final fs = w * 0.075;
    label('PRODUCTION', pad, board.top + board.height * 0.10, fs * 1.05);
    label('SCENE', pad, midTop + 3, fs * 0.8);
    label('TAKE', w * 0.43, midTop + 3, fs * 0.8);
    label('ROLL', w * 0.73, midTop + 3, fs * 0.8);
    label('DIRECTOR:', pad, board.top + board.height * 0.56, fs * 0.8);
    label('CAMERA:', pad, board.top + board.height * 0.735, fs * 0.8);

    // Hinged stick: pivots on its left end.
    final hinge = Offset(2, boardTop - stickH);
    canvas.save();
    canvas.translate(hinge.dx, hinge.dy);
    canvas.rotate(-open * 28 * math.pi / 180);
    _stripes(canvas, Rect.fromLTWH(-2, -stickH - 2, w, stickH));
    canvas.restore();
    // Hinge pin
    canvas.drawCircle(hinge + const Offset(4, -2), w * 0.025, Paint()..color = AppColors.gold);
  }

  @override
  bool shouldRepaint(_ClapperboardPainter old) => old.open != open;
}
