import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/professional.dart';
import '../../state/app_state.dart';

/// Shared admin actions with confirmation + feedback.
abstract final class AdminActions {
  static Future<void> setStatus(BuildContext context, AppState state, Professional p, ProfileStatus status) async {
    if (status == ProfileStatus.rejected) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Reject ${p.name}?'),
          content: const Text('The profile will be hidden from the directory and the owner notified.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Reject', style: TextStyle(color: AppColors.danger)),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    await state.setStatus(p.id, status);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(status == ProfileStatus.approved ? '${p.name} approved — now live in the directory' : '${p.name} rejected'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => state.setStatus(p.id, p.status),
        ),
      ));
  }

  static Future<void> toggleFeatured(BuildContext context, AppState state, Professional p) async {
    if (!p.isApproved) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Approve the profile before featuring it.')));
      return;
    }
    await state.toggleFeatured(p.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(p.isFeatured ? '${p.name} removed from featured' : '${p.name} is now featured')));
  }
}

class KpiTile extends StatelessWidget {
  const KpiTile({super.key, required this.label, required this.value, required this.icon, this.highlight = false, this.onTap, this.caption});
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;
  final VoidCallback? onTap;
  final String? caption;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: highlight ? AppColors.brand.withValues(alpha: 0.6) : AppColors.border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 18, color: highlight ? AppColors.brandDeep : AppColors.inkMuted),
              const Spacer(),
              if (onTap != null) const Icon(Icons.north_east, size: 14, color: AppColors.inkFaint),
            ]),
            const Spacer(),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: double.tryParse(value) ?? 0),
              duration: const Duration(milliseconds: 900),
              curve: const Cubic(0.22, 1, 0.36, 1),
              builder: (_, v, _) => Text(
                double.tryParse(value) == null ? value : v.round().toString(),
                style: AppText.heading(28, weight: FontWeight.w800, color: highlight ? AppColors.brandText : AppColors.ink),
              ),
            ),
            const SizedBox(height: 2),
            Text(label.toUpperCase(), maxLines: 2, style: AppText.tech(9.5)),
            if (caption != null) ...[
              const SizedBox(height: 2),
              Text(caption!, style: AppText.ui(11, color: AppColors.inkFaint)),
            ],
          ]),
        ),
      );
}
