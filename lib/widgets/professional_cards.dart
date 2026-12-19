import 'package:flutter/material.dart';

import '../core/routes.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../data/models/professional.dart';
import '../state/app_scope.dart';
import 'buttons.dart';
import 'labels.dart';
import 'media.dart';

/// Poster card (BookMyShow-style): 4:5 portrait on top, info underneath.
class FeatureProfileCard extends StatelessWidget {
  const FeatureProfileCard({super.key, required this.pro, this.width = 160});
  final Professional pro;
  final double width;

  @override
  Widget build(BuildContext context) {
    final craft = context.watchState.categoryById(pro.craftId);
    return Pressable(
      onTap: () => Routes.openProfile(context, pro.id),
      child: SizedBox(
        width: width,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: Stack(fit: StackFit.expand, children: [
                CinemaImage(pro.photo, initials: pro.initials, cacheWidth: width.round()),
                Positioned(top: 8, right: 8, child: _ShortlistButton(id: pro.id, onMedia: true)),
                if (pro.showreel != null)
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Pressable(
                      onTap: () => Routes.openReel(context, pro.id),
                      borderRadius: 20,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
                        decoration: BoxDecoration(
                          color: AppColors.shade.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.play_arrow_rounded, size: 16, color: AppColors.onMedia),
                          const SizedBox(width: 2),
                          Text('Reel', style: AppText.ui(11.5, weight: FontWeight.w700, color: AppColors.onMedia)),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Flexible(child: Text(pro.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.heading(14.5))),
            if (pro.isVerified) ...[const SizedBox(width: 4), const VerifiedBadge(compact: true)],
          ]),
          const SizedBox(height: 2),
          Text('${craft.singular} · ${pro.city}',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12, color: AppColors.inkMuted)),
        ]),
      ),
    );
  }
}

class _ShortlistButton extends StatelessWidget {
  const _ShortlistButton({required this.id, this.onMedia = false});
  final String id;
  final bool onMedia;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final on = state.isShortlisted(id);
    return RoundIconButton(
      icon: on ? Icons.bookmark : Icons.bookmark_border,
      active: on,
      size: 34,
      translucent: onMedia,
      tooltip: on ? 'Remove from shortlist' : 'Add to shortlist',
      onPressed: () {
        state.toggleShortlist(id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(on ? 'Removed from shortlist' : 'Added to your shortlist'),
            duration: const Duration(milliseconds: 1400),
          ));
      },
    );
  }
}

/// Listing card: photo, name, craft, city, experience, intro, CTAs.
class ProfessionalListCard extends StatelessWidget {
  const ProfessionalListCard({super.key, required this.pro});
  final Professional pro;

  @override
  Widget build(BuildContext context) {
    final craft = context.watchState.categoryById(pro.craftId);
    return Pressable(
      onTap: () => Routes.openProfile(context, pro.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(width: 88, height: 110, child: CinemaImage(pro.photo, initials: pro.initials, cacheWidth: 88)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Row(children: [
                      Flexible(child: Text(pro.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.heading(16.5))),
                      if (pro.isVerified) ...[const SizedBox(width: 4), const VerifiedBadge(compact: true)],
                    ]),
                  ),
                  _ShortlistButton(id: pro.id),
                ]),
                Text(craft.singular, style: AppText.ui(13, weight: FontWeight.w600, color: AppColors.brandText)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.place_outlined, size: 14, color: AppColors.inkMuted),
                  const SizedBox(width: 3),
                  Flexible(child: Text(pro.city, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, color: AppColors.inkMuted))),
                  const SizedBox(width: 10),
                  const Icon(Icons.work_history_outlined, size: 14, color: AppColors.inkMuted),
                  const SizedBox(width: 3),
                  Text('${pro.experienceYears} yrs', style: AppText.ui(12.5, color: AppColors.inkMuted)),
                ]),
                const SizedBox(height: 6),
                Text(pro.headline,
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, color: AppColors.inkMuted, height: 1.4)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            if (pro.showreel != null) ...[
              Expanded(
                child: OutlineAction(
                  label: 'Showreel',
                  icon: Icons.play_circle_outline,
                  height: 40,
                  pill: true,
                  onPressed: () => Routes.openReel(context, pro.id),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: GoldButton(label: 'View Profile', height: 40, pill: true, onPressed: () => Routes.openProfile(context, pro.id)),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Compact row tile for "recently added" and admin lists.
class ProfessionalRowTile extends StatelessWidget {
  const ProfessionalRowTile({super.key, required this.pro, this.trailing, this.onTap, this.subtitle});
  final Professional pro;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final craft = context.watchState.categoryById(pro.craftId);
    return Pressable(
      onTap: onTap ?? () => Routes.openProfile(context, pro.id),
      child: SurfaceCard(
        elevated: true,
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Avatar(path: pro.photo, initials: pro.initials, size: 48, gold: pro.isVerified),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(pro.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(15, weight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle ?? '${craft.singular} · ${pro.city}',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, color: AppColors.inkMuted)),
            ]),
          ),
          trailing ?? const Icon(Icons.chevron_right, color: AppColors.inkFaint),
        ]),
      ),
    );
  }
}
