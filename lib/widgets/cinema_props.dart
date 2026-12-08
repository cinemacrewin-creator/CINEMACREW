import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_text.dart';

// Flat, hand-drawn cinema props in the app's poster palette. All are pure
// vector (CustomPaint), so they stay crisp at any size. `t` is a 0–1 loop
// value used to animate each prop.

const _ink = Color(0xFF18263A);
const _red = Color(0xFFC6303A); // only for 3D-glasses lens and REC light
const _gold = Color(0xFFB38A42);
const _goldDeep = Color(0xFF7F6125);
const _cream = Color(0xFFF2EEE5);
const _silver = Color(0xFFC9CCD6);
const _cyan = Color(0xFF3FC7D9);

void _shadow(Canvas c, Path p, {double blur = 6, Offset off = const Offset(0, 4)}) => c.drawPath(
      p.shift(off),
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );

abstract class _Prop extends StatelessWidget {
  const _Prop({super.key, required this.width, required this.aspect, this.t = 0});
  final double width;
  final double aspect; // height / width
  final double t;
  CustomPainter painter();

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: width, height: width * aspect, child: CustomPaint(painter: painter()));
}

// ---------------------------------------------------------------- film reel
class FilmReelProp extends _Prop {
  const FilmReelProp({super.key, required super.width, super.t}) : super(aspect: 1);
  @override
  CustomPainter painter() => _ReelPainter(t);
}

class _ReelPainter extends CustomPainter {
  _ReelPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2 * 0.96;
    _shadow(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    canvas.drawCircle(c, r * 0.93, Paint()..color = _ink);
    canvas.drawCircle(c, r * 0.85, Paint()..color = _silver);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(2 * math.pi * t);
    final hole = Paint()..color = _ink;
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5;
      canvas.drawCircle(Offset(math.cos(a), math.sin(a)) * r * 0.5, r * 0.2, hole);
    }
    canvas.restore();
    canvas.drawCircle(c, r * 0.15, Paint()..color = _ink);
    canvas.drawCircle(c, r * 0.06, Paint()..color = _silver);
  }

  @override
  bool shouldRepaint(_ReelPainter o) => o.t != t;
}

// ------------------------------------------------------------- movie camera
class MovieCameraProp extends _Prop {
  const MovieCameraProp({super.key, required super.width, super.t}) : super(aspect: 0.8);
  @override
  CustomPainter painter() => _CameraPainter(t);
}

class _CameraPainter extends CustomPainter {
  _CameraPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.04, h * 0.48, w * 0.66, h * 0.36), Radius.circular(w * 0.05));
    _shadow(canvas, Path()..addRRect(body));
    // lens hood (trapezoid)
    final lens = Path()
      ..moveTo(w * 0.70, h * 0.56)
      ..lineTo(w * 0.96, h * 0.46)
      ..lineTo(w * 0.96, h * 0.86)
      ..lineTo(w * 0.70, h * 0.76)
      ..close();
    canvas.drawPath(lens, Paint()..color = _ink);
    canvas.drawRRect(body, Paint()..color = _ink);
    // two reels on top, spinning
    for (final (cx, rr) in [(0.22, 0.17), (0.52, 0.15)]) {
      final c = Offset(w * cx, h * 0.30);
      final r = w * rr;
      canvas.drawCircle(c, r, Paint()..color = _ink);
      canvas.drawCircle(c, r * 0.82, Paint()..color = _silver);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(2 * math.pi * t * (cx < 0.3 ? 1 : -1.2));
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 2;
        canvas.drawCircle(Offset(math.cos(a), math.sin(a)) * r * 0.45, r * 0.2, Paint()..color = _ink);
      }
      canvas.restore();
      canvas.drawCircle(c, r * 0.12, Paint()..color = _ink);
    }
    // details: red REC light + white band
    canvas.drawCircle(Offset(w * 0.12, h * 0.56), w * 0.025, Paint()..color = (t * 4 % 1) < 0.5 ? _red : const Color(0xFF5A1012));
    canvas.drawRect(Rect.fromLTWH(w * 0.04, h * 0.70, w * 0.66, h * 0.03), Paint()..color = Colors.white24);
    // tripod stub
    canvas.drawRect(Rect.fromLTWH(w * 0.32, h * 0.84, w * 0.08, h * 0.12), Paint()..color = _ink);
  }

  @override
  bool shouldRepaint(_CameraPainter o) => o.t != t;
}

// ----------------------------------------------------------- popcorn bucket
class PopcornProp extends _Prop {
  const PopcornProp({super.key, required super.width, super.t}) : super(aspect: 1.15);
  @override
  CustomPainter painter() => _PopcornPainter(t);
}

class _PopcornPainter extends CustomPainter {
  _PopcornPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final top = h * 0.40, bot = h * 0.98;
    final bucket = Path()
      ..moveTo(w * 0.08, top)
      ..lineTo(w * 0.92, top)
      ..lineTo(w * 0.80, bot)
      ..lineTo(w * 0.20, bot)
      ..close();
    _shadow(canvas, bucket);
    // kernels mound
    final k = Paint()..color = _cream;
    final ko = Paint()
      ..color = const Color(0xFFE8C77A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.012;
    final rnd = math.Random(4);
    for (var i = 0; i < 16; i++) {
      final x = w * (0.14 + rnd.nextDouble() * 0.72);
      final y = top - h * (0.02 + rnd.nextDouble() * 0.16) * (1 - ((x / w - 0.5).abs() * 1.2));
      final r = w * (0.07 + rnd.nextDouble() * 0.04);
      canvas.drawCircle(Offset(x, y), r, k);
      canvas.drawCircle(Offset(x, y), r, ko);
    }
    // popping kernels (3, staggered)
    for (var i = 0; i < 3; i++) {
      final p = (t * 3 + i / 3) % 1;
      final x = w * (0.30 + i * 0.2) + math.sin(p * math.pi * 2 + i) * w * 0.06;
      final y = top - h * 0.18 - math.sin(p * math.pi) * h * 0.30;
      canvas.drawCircle(Offset(x, y), w * 0.06, k);
      canvas.drawCircle(Offset(x, y), w * 0.06, ko);
    }
    // striped bucket
    canvas.save();
    canvas.clipPath(bucket);
    canvas.drawPath(bucket, Paint()..color = Colors.white);
    for (var i = 0; i < 5; i++) {
      final x0 = w * (0.08 + i * 0.2);
      canvas.drawPath(
        Path()
          ..moveTo(x0, top)
          ..lineTo(x0 + w * 0.1, top)
          ..lineTo(x0 + w * 0.1 - (x0 + w * 0.05 - w / 2) * 0.25, bot)
          ..lineTo(x0 - (x0 + w * 0.05 - w / 2) * 0.25, bot)
          ..close(),
        Paint()..color = _gold,
      );
    }
    canvas.restore();
    // white outline so the red bucket reads on red backgrounds
    canvas.drawPath(
      bucket,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..strokeJoin = StrokeJoin.round,
    );
    final rim = Rect.fromLTWH(w * 0.05, top - h * 0.01, w * 0.9, h * 0.06);
    canvas.drawRect(rim.inflate(w * 0.018), Paint()..color = Colors.white);
    canvas.drawRect(rim, Paint()..color = _gold);
    // label
    final tp = TextPainter(
      text: TextSpan(
        text: 'POP',
        style: TextStyle(fontFamily: AppText.display, fontWeight: FontWeight.w700, fontSize: w * 0.2, color: _ink),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final lr = Rect.fromCenter(center: Offset(w / 2, h * 0.70), width: tp.width + w * 0.12, height: tp.height + h * 0.02);
    canvas.drawRRect(RRect.fromRectAndRadius(lr, Radius.circular(w * 0.04)), Paint()..color = Colors.white);
    tp.paint(canvas, Offset(w / 2 - tp.width / 2, h * 0.70 - tp.height / 2));
  }

  @override
  bool shouldRepaint(_PopcornPainter o) => o.t != t;
}

// ---------------------------------------------------------------- megaphone
class MegaphoneProp extends _Prop {
  const MegaphoneProp({super.key, required super.width, super.t}) : super(aspect: 0.8);
  @override
  CustomPainter painter() => _MegaphonePainter(t);
}

class _MegaphonePainter extends CustomPainter {
  _MegaphonePainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final cone = Path()
      ..moveTo(w * 0.12, h * 0.42)
      ..lineTo(w * 0.58, h * 0.16)
      ..lineTo(w * 0.58, h * 0.84)
      ..lineTo(w * 0.12, h * 0.58)
      ..close();
    _shadow(canvas, cone);
    canvas.drawPath(cone, Paint()..color = _ink);
    // white bell rim
    final bell = Rect.fromCenter(center: Offset(w * 0.58, h * 0.5), width: w * 0.16, height: h * 0.68);
    canvas.drawOval(bell, Paint()..color = Colors.white);
    canvas.drawOval(bell.deflate(w * 0.025), Paint()..color = const Color(0xFFE9E5EE));
    // mouthpiece + handle
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.02, h * 0.40, w * 0.12, h * 0.20), Radius.circular(w * 0.03)), Paint()..color = _ink);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.26, h * 0.56, w * 0.07, h * 0.26), Radius.circular(w * 0.02)), Paint()..color = _ink);
    // pulsing sound waves
    for (var i = 0; i < 3; i++) {
      final p = (t * 2 + i / 3) % 1;
      final r = w * (0.14 + p * 0.26);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(w * 0.62, h * 0.5), radius: r),
        -0.6,
        1.2,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: (1 - p) * 0.95)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = w * 0.035,
      );
    }
  }

  @override
  bool shouldRepaint(_MegaphonePainter o) => o.t != t;
}

// ------------------------------------------------------------------- ticket
class TicketProp extends _Prop {
  const TicketProp({super.key, required super.width}) : super(aspect: 0.5);
  @override
  CustomPainter painter() => _TicketPainter();
}

class _TicketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final r = h * 0.14;
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(h * 0.1)));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, h / 2), radius: r))
      ..addOval(Rect.fromCircle(center: Offset(w, h / 2), radius: r));
    final ticket = Path.combine(PathOperation.difference, body, notches);
    _shadow(canvas, ticket);
    canvas.drawPath(ticket, Paint()..color = _cream);
    canvas.drawPath(
      ticket,
      Paint()
        ..color = _goldDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02,
    );
    // perforation
    final dot = Paint()..color = _goldDeep.withValues(alpha: 0.6);
    for (var y = h * 0.12; y < h * 0.9; y += h * 0.1) {
      canvas.drawCircle(Offset(w * 0.72, y), w * 0.008, dot);
    }
    void text(String t, double x, double y, double size, Color c, {FontWeight wt = FontWeight.w700}) {
      final tp = TextPainter(
        text: TextSpan(text: t, style: TextStyle(fontFamily: AppText.display, fontSize: size, fontWeight: wt, color: c, letterSpacing: size * 0.08)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x, y - tp.height / 2));
    }

    text('ADMIT', w * 0.12, h * 0.36, h * 0.24, _ink);
    text('ONE', w * 0.12, h * 0.66, h * 0.24, _goldDeep);
    canvas.save();
    canvas.translate(w * 0.86, h * 0.5);
    canvas.rotate(-math.pi / 2);
    final tp = TextPainter(
      text: TextSpan(text: 'No. 03', style: TextStyle(fontFamily: AppText.display, fontSize: h * 0.16, color: _ink)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TicketPainter o) => false;
}

// --------------------------------------------------------------- 3D glasses
class Glasses3DProp extends _Prop {
  const Glasses3DProp({super.key, required super.width}) : super(aspect: 0.4);
  @override
  CustomPainter painter() => _GlassesPainter();
}

class _GlassesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final frame = RRect.fromRectAndRadius(Rect.fromLTWH(0, h * 0.1, w, h * 0.8), Radius.circular(h * 0.2));
    _shadow(canvas, Path()..addRRect(frame));
    canvas.drawRRect(frame, Paint()..color = Colors.white);
    final l = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.07, h * 0.25, w * 0.36, h * 0.5), Radius.circular(h * 0.12));
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.57, h * 0.25, w * 0.36, h * 0.5), Radius.circular(h * 0.12));
    canvas.drawRRect(l, Paint()..color = _red);
    canvas.drawRRect(r, Paint()..color = _cyan);
    // shine
    final shine = Paint()..color = Colors.white.withValues(alpha: 0.45);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.11, h * 0.3, w * 0.1, h * 0.12), Radius.circular(h * 0.05)), shine);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.61, h * 0.3, w * 0.1, h * 0.12), Radius.circular(h * 0.05)), shine);
    // bridge notch
    canvas.drawOval(Rect.fromCenter(center: Offset(w / 2, h * 0.9), width: w * 0.14, height: h * 0.4), Paint()..color = const Color(0x00000000));
  }

  @override
  bool shouldRepaint(_GlassesPainter o) => false;
}

// --------------------------------------------------------------- film strip
/// A long film strip whose frames run sideways. Use a wide width.
class FilmStripProp extends StatelessWidget {
  const FilmStripProp({super.key, required this.width, required this.height, this.t = 0});
  final double width;
  final double height;
  final double t;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: width, height: height, child: CustomPaint(painter: _StripPainter(t)));
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = _ink);
    final hole = Paint()..color = _cream;
    final holeW = h * 0.12, gap = h * 0.22;
    final shift = (t * gap * 30) % gap;
    for (var x = -gap + shift; x < w + gap; x += gap) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, h * 0.07, holeW, h * 0.12), Radius.circular(h * 0.03)), hole);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, h * 0.81, holeW, h * 0.12), Radius.circular(h * 0.03)), hole);
    }
    final frameW = h * 0.9;
    final fShift = (t * gap * 30) % (frameW + h * 0.1);
    final frame = Paint()..color = const Color(0xFF2C3D57);
    for (var x = -frameW + fShift; x < w + frameW; x += frameW + h * 0.1) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, h * 0.26, frameW, h * 0.48), Radius.circular(h * 0.04)), frame);
    }
  }

  @override
  bool shouldRepaint(_StripPainter o) => o.t != t;
}

// --------------------------------------------------------------------- star
class TwinkleStar extends StatelessWidget {
  const TwinkleStar({super.key, required this.size, required this.t, this.color = Colors.white});
  final double size;
  final double t;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = 0.7 + 0.3 * (0.5 + 0.5 * math.sin(2 * math.pi * t));
    return Transform.scale(scale: s, child: Icon(Icons.auto_awesome, size: size, color: color));
  }
}
