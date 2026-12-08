import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';

/// Asset image with a shimmer placeholder while decoding and a graceful
/// fallback (initials) when no photo is set.
class CinemaImage extends StatelessWidget {
  const CinemaImage(
    this.path, {
    super.key,
    this.fit = BoxFit.cover,
    this.initials,
    this.cacheWidth,
    this.alignment = Alignment.center,
  });

  final String path;
  final BoxFit fit;
  final String? initials;
  final int? cacheWidth;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) return _Placeholder(initials: initials);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cw = cacheWidth == null ? null : (cacheWidth! * dpr).round();
    // Bundled sample media lives under assets/; anything else is a photo the
    // user picked on their phone (absolute file path).
    final ImageProvider provider = path.startsWith('assets/')
        ? AssetImage(path)
        : FileImage(File(path)) as ImageProvider;
    return Image(
      image: cw == null ? provider : ResizeImage(provider, width: cw, policy: ResizeImagePolicy.fit),
      fit: fit,
      alignment: alignment,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, sync) {
        if (sync) return child;
        return Stack(fit: StackFit.passthrough, children: [
          if (frame == null) const Positioned.fill(child: Shimmer()),
          AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 320),
            curve: const Cubic(0.22, 1, 0.36, 1),
            child: child,
          ),
        ]);
      },
      errorBuilder: (_, _, _) => _Placeholder(initials: initials),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.initials});
  final String? initials;

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.brandTint,
        alignment: Alignment.center,
        child: initials == null
            ? const Icon(Icons.image_outlined, color: AppColors.inkFaint)
            : Text(initials!, style: AppText.heading(26, color: AppColors.brandText)),
      );
}

/// Animated shimmer block (idea 4 — skeletons instead of spinners).
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, this.radius = 0});
  final double radius;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = _c.value * 2 - 0.5;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: const [AppColors.surfaceAlt, Color(0xFFF8F8FA), AppColors.surfaceAlt],
                stops: [(t - 0.3).clamp(0, 1), t.clamp(0, 1), (t + 0.3).clamp(0, 1)],
              ),
            ),
          );
        },
      );
}

/// Skeleton block with fixed size.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 14, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: width, height: height, child: Shimmer(radius: radius));
}

/// Full-screen skeleton used while the mock repositories "load".
class PageSkeleton extends StatelessWidget {
  const PageSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            const Row(children: [
              SkeletonBox(width: 120, height: 20),
              Spacer(),
              SkeletonBox(width: 40, height: 40, radius: 20),
            ]),
            const SizedBox(height: 20),
            const SkeletonBox(height: 50, radius: 14),
            const SizedBox(height: 20),
            Row(children: [
              for (var i = 0; i < 4; i++) ...[
                const Expanded(child: SkeletonBox(height: 64, radius: 16)),
                if (i < 3) const SizedBox(width: 12),
              ],
            ]),
            const SizedBox(height: 20),
            const SkeletonBox(height: 170, radius: 16),
            const SizedBox(height: 20),
            const SkeletonBox(width: 160, height: 18),
            const SizedBox(height: 12),
            for (var i = 0; i < 3; i++) ...[
              const SkeletonBox(height: 84, radius: 16),
              const SizedBox(height: 10),
            ],
          ],
        ),
      );
}

/// Circular avatar with hairline (gold ring when verified).
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.path, required this.initials, this.size = 44, this.gold = false});
  final String path;
  final String initials;
  final double size;
  final bool gold;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(gold ? 2 : 0),
        decoration: BoxDecoration(shape: BoxShape.circle, color: gold ? AppColors.brand : null),
        child: Container(
          padding: EdgeInsets.all(gold ? 1.5 : 0),
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
          child: ClipOval(child: CinemaImage(path, initials: initials, cacheWidth: size.round())),
        ),
      );
}

/// Light card: soft grey fill, hairline border, 16px radius.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.elevated = false,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  /// White card with a soft shadow instead of a grey fill.
  final bool elevated;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? (elevated ? AppColors.bg : AppColors.surface),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor ?? AppColors.border),
          boxShadow: elevated ? AppColors.softShadow : null,
        ),
        child: child,
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.brandTint),
            child: Icon(icon, color: AppColors.brandDeep, size: 30),
          ),
          const SizedBox(height: 20),
          Text(title, textAlign: TextAlign.center, style: AppText.heading(18)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: AppText.ui(14, color: AppColors.inkMuted)),
          if (action != null) ...[const SizedBox(height: 24), action!],
        ]),
      );
}
