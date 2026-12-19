import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../data/models/professional.dart';
import 'buttons.dart';

/// Uppercase monospace metadata (dates, timecodes, counts).
class MonoLabel extends StatelessWidget {
  const MonoLabel(this.text, {super.key, this.color = AppColors.inkMuted, this.size = 10.5, this.weight = FontWeight.w500});
  final String text;
  final Color color;
  final double size;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: AppText.tech(size, color: color, weight: weight), maxLines: 1, overflow: TextOverflow.ellipsis);
}

/// Gold "verified" seal.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.compact = false, this.onMedia = false});
  final bool compact;
  final bool onMedia;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return const Icon(Icons.verified_rounded, size: 17, color: AppColors.brandDeep);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: onMedia ? AppColors.brand : AppColors.brandTint,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.verified_rounded, size: 13, color: onMedia ? AppColors.onBrand : AppColors.brandDeep),
        const SizedBox(width: 4),
        Text('Guild verified',
            style: AppText.ui(11, weight: FontWeight.w700, color: onMedia ? AppColors.onBrand : AppColors.brandText)),
      ]),
    );
  }
}

/// Small 8px-radius tag (skills, languages, specs).
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.icon, this.mono = false, this.color = AppColors.ink, this.background});
  final String label;
  final IconData? icon;
  final bool mono;
  final Color color;
  final Color? background;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: background ?? AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 13, color: color == AppColors.ink ? AppColors.inkMuted : color), const SizedBox(width: 6)],
          Text(mono ? label.toUpperCase() : label,
              style: mono ? AppText.tech(10, color: color) : AppText.ui(12.5, weight: FontWeight.w500, color: color)),
        ]),
      );
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final ProfileStatus status;

  @override
  Widget build(BuildContext context) => StatusChip(
        label: switch (status) {
          ProfileStatus.approved => 'Approved',
          ProfileStatus.pending => 'Pending',
          ProfileStatus.rejected => 'Rejected',
        },
        color: switch (status) {
          ProfileStatus.approved => AppColors.success,
          ProfileStatus.pending => AppColors.warning,
          ProfileStatus.rejected => AppColors.danger,
        },
      );
}

/// Coloured dot + label chip on an opaque white base (legible on photos too).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color, this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Color.alphaBlend(color.withValues(alpha: 0.12), Colors.white),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null)
            Icon(icon, size: 12, color: color)
          else
            Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(label, style: AppText.ui(11, weight: FontWeight.w700, color: color)),
        ]),
      );
}

/// Section heading with optional eyebrow and trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.eyebrow, this.action, this.onAction, this.padding});
  final String title;
  final String? eyebrow;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding ?? const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.heading(19)),
                if (eyebrow != null) ...[
                  const SizedBox(height: 2),
                  Text(eyebrow!, style: AppText.ui(12.5, color: AppColors.inkMuted)),
                ],
              ]),
            ),
            if (action != null)
              Pressable(
                onTap: onAction,
                borderRadius: 8,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(action!, style: AppText.ui(13, weight: FontWeight.w700, color: AppColors.brandText)),
                    const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.brandText),
                  ]),
                ),
              ),
          ],
        ),
      );
}

/// Pill-shaped selectable filter chip. Selected = solid ink (high contrast).
class FilterPill extends StatelessWidget {
  const FilterPill({super.key, required this.label, required this.selected, this.onTap, this.icon, this.trailingIcon});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.ink;
    return Pressable(
      onTap: onTap,
      borderRadius: 20,
      child: AnimatedContainer(
        duration: Motion.medium,
        curve: Motion.ease,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.ink : AppColors.border, width: 1.2),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 15, color: fg), const SizedBox(width: 6)],
          Text(label, style: AppText.ui(13, weight: FontWeight.w600, color: fg)),
          if (trailingIcon != null) ...[const SizedBox(width: 2), Icon(trailingIcon, size: 18, color: fg)],
        ]),
      ),
    );
  }
}

/// Banner that reminds viewers this is demo data.
class DemoRibbon extends StatelessWidget {
  const DemoRibbon({super.key, this.text = 'Demo build · all data is fictional and stored locally'});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.inkMuted),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppText.ui(12, color: AppColors.inkMuted))),
        ]),
      );
}
