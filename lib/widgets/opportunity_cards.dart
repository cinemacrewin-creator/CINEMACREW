import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/routes.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../data/models/opportunity.dart';
import '../state/app_scope.dart';
import 'buttons.dart';
import 'labels.dart';
import 'media.dart';

(IconData, Color, Color) typeStyle(OpportunityType t) => switch (t) {
      OpportunityType.audition => (Icons.theater_comedy_outlined, AppColors.tintRose, AppColors.inkRose),
      OpportunityType.crewCall => (Icons.handyman_outlined, AppColors.tintBlue, AppColors.inkBlue),
      OpportunityType.event => (Icons.event_outlined, AppColors.tintGreen, AppColors.inkGreen),
    };

/// Coloured type chip: Audition / Crew call / Event.
class TypeChip extends StatelessWidget {
  const TypeChip(this.type, {super.key, this.onMedia = false});
  final OpportunityType type;
  final bool onMedia;

  @override
  Widget build(BuildContext context) {
    final (icon, bg, fg) = typeStyle(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: onMedia ? Colors.white : bg, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: fg),
        const SizedBox(width: 4),
        Text(type.label, style: AppText.ui(11, weight: FontWeight.w700, color: fg)),
      ]),
    );
  }
}

/// "Closes in 2 days" — red when ≤ 3 days (idea 1).
class DeadlineChip extends StatelessWidget {
  const DeadlineChip(this.deadline, {super.key});
  final DateTime deadline;

  @override
  Widget build(BuildContext context) {
    final (label, urgent) = Fmt.deadline(deadline);
    return StatusChip(
      label: label,
      color: urgent ? AppColors.danger : AppColors.inkMuted,
      icon: urgent ? Icons.local_fire_department_rounded : Icons.schedule_rounded,
    );
  }
}

/// Small state indicator for the member's relation to a posting.
class MatchChip extends StatelessWidget {
  const MatchChip({super.key, required this.opportunity});
  final Opportunity opportunity;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final app = state.myApplicationFor(opportunity.id);
    if (app != null) {
      return StatusChip(label: app.status.label, color: AppColors.inkBlue, icon: Icons.check_circle_rounded);
    }
    if (state.isMyPosting(opportunity)) {
      return StatusChip(label: 'Your posting', color: AppColors.brandText, icon: Icons.campaign_rounded);
    }
    if (state.myProfile == null || !opportunity.hasRequirements) return const SizedBox.shrink();
    return state.matchFor(opportunity).eligible
        ? const StatusChip(label: 'You match', color: AppColors.success, icon: Icons.bolt_rounded)
        : const SizedBox.shrink();
  }
}

/// Wide list card used in the Auditions tab.
class OpportunityCard extends StatelessWidget {
  const OpportunityCard({super.key, required this.opportunity});
  final Opportunity opportunity;

  @override
  Widget build(BuildContext context) {
    final o = opportunity;
    final state = context.watchState;
    final crafts = o.crafts.map((c) => state.categoryById(c).name).join(', ');
    return Pressable(
      onTap: () => Routes.openOpportunity(context, o.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(width: 84, height: 104, child: CinemaImage(o.poster, cacheWidth: 84)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: 6, runSpacing: 6, children: [TypeChip(o.type), MatchChip(opportunity: o)]),
                const SizedBox(height: 8),
                Text(o.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.heading(15.5, height: 1.25)),
                const SizedBox(height: 4),
                Text(o.organiser, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: AppText.ui(12.5, weight: FontWeight.w600, color: AppColors.inkMuted)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.place_outlined, size: 14, color: AppColors.inkMuted),
                  const SizedBox(width: 3),
                  Flexible(child: Text(o.city, style: AppText.ui(12.5, color: AppColors.inkMuted))),
                  const SizedBox(width: 10),
                  const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.inkMuted),
                  const SizedBox(width: 4),
                  Text(Fmt.shortDate(o.eventDate), style: AppText.ui(12.5, color: AppColors.inkMuted)),
                ]),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          if (crafts.isNotEmpty) ...[
            Text('Looking for: $crafts', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: AppText.ui(12.5, weight: FontWeight.w500)),
            const SizedBox(height: 10),
          ],
          Row(children: [
            DeadlineChip(o.deadline),
            const Spacer(),
            _ApplyPill(opportunity: o),
          ]),
        ]),
      ),
    );
  }
}

/// Poster-style card for horizontal rows (BookMyShow-like): image on top,
/// info and an Apply pill below.
class OpportunityPosterCard extends StatelessWidget {
  const OpportunityPosterCard({super.key, required this.opportunity, this.width = 220});
  final Opportunity opportunity;
  final double width;

  @override
  Widget build(BuildContext context) {
    final o = opportunity;
    return Pressable(
      onTap: () => Routes.openOpportunity(context, o.id),
      child: SizedBox(
        width: width,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 11,
              child: Stack(fit: StackFit.expand, children: [
                CinemaImage(o.poster, cacheWidth: width.round()),
                Positioned(left: 8, top: 8, child: TypeChip(o.type, onMedia: true)),
                Positioned(left: 8, bottom: 8, child: DeadlineChip(o.deadline)),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          Text(o.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.heading(14.5, height: 1.25)),
          const SizedBox(height: 4),
          Text('${o.organiser} · ${o.city}', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: AppText.ui(12, color: AppColors.inkMuted)),
          const SizedBox(height: 8),
          _ApplyPill(opportunity: o),
        ]),
      ),
    );
  }
}

class _ApplyPill extends StatelessWidget {
  const _ApplyPill({required this.opportunity});
  final Opportunity opportunity;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final o = opportunity;
    if (state.isMyPosting(o)) {
      return OutlineAction(
        label: '${state.applicantCount(o.id)} applicants',
        expand: false,
        pill: true,
        height: 34,
        onPressed: () => Routes.openApplicants(context, o.id),
      );
    }
    if (state.myApplicationFor(o.id) != null) {
      return OutlineAction(
        label: o.type == OpportunityType.event ? 'Registered' : 'Applied',
        icon: Icons.check_rounded,
        expand: false,
        pill: true,
        height: 34,
        onPressed: () => Routes.openOpportunity(context, o.id),
      );
    }
    return GoldButton(
      label: o.type == OpportunityType.event ? 'Register' : 'Apply',
      expand: false,
      pill: true,
      height: 34,
      onPressed: () => Routes.openOpportunity(context, o.id, apply: true),
    );
  }
}
