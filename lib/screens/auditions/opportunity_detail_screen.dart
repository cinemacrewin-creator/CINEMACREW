import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/matching.dart';
import '../../data/models/opportunity.dart';
import '../../state/app_scope.dart';
import '../../state/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../widgets/opportunity_cards.dart';

class OpportunityDetailScreen extends StatefulWidget {
  const OpportunityDetailScreen({super.key, required this.opportunityId, this.openApply = false});
  final String opportunityId;
  final bool openApply;

  @override
  State<OpportunityDetailScreen> createState() => _OpportunityDetailScreenState();
}

class _OpportunityDetailScreenState extends State<OpportunityDetailScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.openApply) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final state = context.readState;
        final o = state.opportunityById(widget.opportunityId);
        if (o != null && _blocker(state, o) == null) _showApplySheet(o);
      });
    }
  }

  /// Why the member can't apply right now (null = can apply).
  String? _blocker(AppState state, Opportunity o) {
    if (!o.isOpen) return 'Applications closed';
    if (!state.isLoggedIn) return 'login';
    if (state.myProfile == null) return 'profile';
    if (state.myApplicationFor(o.id) != null) return 'applied';
    if (o.hasRequirements && !state.matchFor(o).eligible) return 'ineligible';
    return null;
  }

  Future<void> _showApplySheet(Opportunity o) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ApplySheet(opportunity: o),
    );
    if (done == true && mounted) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(o.type == OpportunityType.event ? 'You’re registered!' : 'Application sent to ${o.organiser}'),
        action: SnackBarAction(label: 'Track', onPressed: () => Routes.openMyApplications(context)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final o = state.opportunityById(widget.opportunityId);
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.event_busy_outlined, title: 'Posting unavailable', message: 'It may have been removed.'),
      );
    }
    final mine = state.isMyPosting(o);
    final app = state.myApplicationFor(o.id);
    final match = state.myProfile == null ? null : state.matchFor(o);
    final reached = state.matchingMemberCount(o);

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: MediaQuery.sizeOf(context).width * 0.66,
          backgroundColor: AppColors.shade,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: RoundIconButton(icon: Icons.arrow_back, translucent: true, onPressed: () => Navigator.maybePop(context)),
          ),
          actions: [
            RoundIconButton(
              icon: Icons.ios_share,
              translucent: true,
              tooltip: 'Share',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: 'https://cinemacrew.app/o/${o.id} (demo link)'));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied (demo)')));
              },
            ),
            const SizedBox(width: 16),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              CinemaImage(o.poster),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [Color(0x880A0A0C), Color(0x000A0A0C)],
                  ),
                ),
              ),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          sliver: SliverList.list(children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              TypeChip(o.type),
              if (o.status == PostingStatus.live) DeadlineChip(o.deadline) else _PostingStatusChip(o.status),
            ]),
            const SizedBox(height: 12),
            Text(o.title, style: AppText.heading(24, weight: FontWeight.w800, height: 1.15)),
            const SizedBox(height: 12),
            Row(children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10)),
                child: Text(o.organiser[0], style: AppText.heading(16)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.organiser, style: AppText.ui(14.5, weight: FontWeight.w700)),
                  Text('Posted ${Fmt.ago(o.postedAt)}', style: AppText.ui(12, color: AppColors.inkMuted)),
                ]),
              ),
            ]),
            if (o.roleName != null) ...[
              const SizedBox(height: 16),
              SurfaceCard(
                color: AppColors.brandTint,
                borderColor: AppColors.brandTint,
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const Icon(Icons.person_pin_outlined, color: AppColors.brandDeep),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('ROLE', style: AppText.tech(9.5, color: AppColors.brandText)),
                      Text(o.roleName!, style: AppText.ui(14.5, weight: FontWeight.w600)),
                    ]),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 16),
            _FactsGrid(o: o),
            if (app != null) ...[
              const SizedBox(height: 24),
              _Tracker(status: app.status, isEvent: o.type == OpportunityType.event),
            ],
            const SizedBox(height: 24),
            Text('Who can apply', style: AppText.heading(18)),
            const SizedBox(height: 10),
            _Requirements(o: o, match: match),
            if (o.status == PostingStatus.live) ...[
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.send_rounded, size: 15, color: AppColors.inkMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    o.hasRequirements
                        ? 'Delivered directly to $reached matching ${reached == 1 ? 'member' : 'members'}'
                        : 'Open to all members',
                    style: AppText.ui(12.5, color: AppColors.inkMuted),
                  ),
                ),
              ]),
            ],
            const SizedBox(height: 24),
            Text('About', style: AppText.heading(18)),
            const SizedBox(height: 8),
            Text(o.description, style: AppText.ui(14.5, color: AppColors.inkMuted, height: 1.6)),
            if (mine) ...[
              const SizedBox(height: 24),
              Pressable(
                onTap: () => Routes.openApplicants(context, o.id),
                child: SurfaceCard(
                  child: Row(children: [
                    const Icon(Icons.groups_2_outlined, color: AppColors.inkBlue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('${state.applicantCount(o.id)} applicants', style: AppText.ui(15, weight: FontWeight.w600)),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.inkFaint),
                  ]),
                ),
              ),
            ],
            if (app != null && app.status == ApplicationStatus.applied) ...[
              const SizedBox(height: 16),
              Center(
                child: LinkText('Withdraw application', color: AppColors.danger, size: 13, onTap: () async {
                  await state.withdraw(app.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application withdrawn')));
                  }
                }),
              ),
            ],
          ]),
        ),
      ]),
      bottomNavigationBar: _BottomBar(
        o: o,
        blocker: _blocker(state, o),
        mine: mine,
        onApply: () => _showApplySheet(o),
      ),
    );
  }
}

class _PostingStatusChip extends StatelessWidget {
  const _PostingStatusChip(this.status);
  final PostingStatus status;
  @override
  Widget build(BuildContext context) => StatusChip(
        label: status.label,
        color: switch (status) {
          PostingStatus.pending => AppColors.warning,
          PostingStatus.live => AppColors.success,
          PostingStatus.rejected => AppColors.danger,
          PostingStatus.closed => AppColors.inkMuted,
        },
      );
}

class _FactsGrid extends StatelessWidget {
  const _FactsGrid({required this.o});
  final Opportunity o;

  @override
  Widget build(BuildContext context) {
    final facts = [
      (Icons.calendar_today_outlined, AppColors.tintBlue, AppColors.inkBlue, 'Date', '${Fmt.date(o.eventDate)} · ${Fmt.time(o.eventDate)}'),
      (Icons.place_outlined, AppColors.tintRose, AppColors.inkRose, o.city, o.venue),
      (Icons.payments_outlined, AppColors.tintGreen, AppColors.inkGreen, 'Compensation', o.compensation.isEmpty ? '—' : o.compensation),
      (Icons.hourglass_bottom_rounded, AppColors.tintViolet, AppColors.inkViolet, 'Apply by', Fmt.date(o.deadline)),
    ];
    return Column(children: [
      for (final f in facts)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: f.$2, borderRadius: BorderRadius.circular(12)),
              child: Icon(f.$1, color: f.$3, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.$4, style: AppText.ui(12, color: AppColors.inkMuted)),
                Text(f.$5, style: AppText.ui(14.5, weight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
    ]);
  }
}

class _Requirements extends StatelessWidget {
  const _Requirements({required this.o, required this.match});
  final Opportunity o;
  final MatchResult? match;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final criteria = match?.criteria ?? state.matchFor(o).criteria;
    if (criteria.isEmpty) {
      return SurfaceCard(
        child: Row(children: [
          const Icon(Icons.public_rounded, color: AppColors.success),
          const SizedBox(width: 12),
          Expanded(child: Text('Open to all CinemaCinema members', style: AppText.ui(14, weight: FontWeight.w500))),
        ]),
      );
    }
    final personal = match != null;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(children: [
        for (final c in criteria)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(
                !personal
                    ? Icons.circle
                    : c.met == true
                        ? Icons.check_circle_rounded
                        : c.met == null
                            ? Icons.help_rounded
                            : Icons.cancel_rounded,
                size: personal ? 20 : 7,
                color: !personal
                    ? AppColors.inkFaint
                    : c.met == true
                        ? AppColors.success
                        : c.met == null
                            ? AppColors.warning
                            : AppColors.danger,
              ),
              SizedBox(width: personal ? 10 : 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.label, style: AppText.ui(14, weight: FontWeight.w500)),
                  if (personal && c.met == null && c.hint != null)
                    Text(c.hint!, style: AppText.ui(12, color: AppColors.warning)),
                ]),
              ),
            ]),
          ),
        if (personal) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Icon(match!.eligible ? Icons.bolt_rounded : Icons.info_outline_rounded,
                  size: 18, color: match!.eligible ? AppColors.success : AppColors.inkMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  match!.eligible ? 'Your profile matches every requirement' : 'Your profile doesn’t meet every requirement',
                  style: AppText.ui(13, weight: FontWeight.w600, color: match!.eligible ? AppColors.success : AppColors.inkMuted),
                ),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// Applicant progress: Applied → Shortlisted → Audition call → Result.
class _Tracker extends StatelessWidget {
  const _Tracker({required this.status, required this.isEvent});
  final ApplicationStatus status;
  final bool isEvent;

  @override
  Widget build(BuildContext context) {
    if (isEvent) {
      return const SurfaceCard(
        child: Row(children: [
          Icon(Icons.check_circle_rounded, color: AppColors.success),
          SizedBox(width: 12),
          Expanded(child: Text('You’re registered for this event.')),
        ]),
      );
    }
    final steps = ['Applied', 'Shortlisted', 'Audition', status == ApplicationStatus.notSelected ? 'Not selected' : 'Selected'];
    final current = status.step;
    final failed = status == ApplicationStatus.notSelected;
    return SurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('YOUR APPLICATION', style: AppText.tech(10)),
        const SizedBox(height: 14),
        Row(children: [
          for (var i = 0; i < steps.length; i++) ...[
            Expanded(
              child: Column(children: [
                AnimatedContainer(
                  duration: Motion.medium,
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= current ? (failed && i == 3 ? AppColors.danger : AppColors.brand) : AppColors.surfaceAlt,
                  ),
                  child: Icon(
                    i < current || (i == current && i < 3) ? Icons.check_rounded : (failed && i == 3 ? Icons.close_rounded : Icons.circle),
                    size: i <= current ? 15 : 6,
                    color: i <= current ? (failed && i == 3 ? Colors.white : AppColors.onBrand) : AppColors.inkFaint,
                  ),
                ),
                const SizedBox(height: 6),
                Text(steps[i],
                    textAlign: TextAlign.center,
                    style: AppText.ui(11, weight: i == current ? FontWeight.w700 : FontWeight.w500,
                        color: i <= current ? AppColors.ink : AppColors.inkFaint)),
              ]),
            ),
          ],
        ]),
      ]),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.o, required this.blocker, required this.mine, required this.onApply});
  final Opportunity o;
  final String? blocker;
  final bool mine;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final isEvent = o.type == OpportunityType.event;
    Widget child;
    if (mine) {
      child = GoldButton(label: 'View applicants', icon: Icons.groups_2_outlined, onPressed: () => Routes.openApplicants(context, o.id));
    } else {
      child = switch (blocker) {
        null => GoldButton(label: isEvent ? 'Register' : 'Apply now', icon: Icons.send_rounded, onPressed: onApply),
        'login' => GoldButton(label: 'Log in to apply', onPressed: () => Routes.openLogin(context)),
        'profile' => GoldButton(label: 'Create your profile to apply', onPressed: () => Routes.openProfileForm(context)),
        'applied' => OutlineAction(
            label: isEvent ? 'You’re registered' : 'Applied · track in My applications',
            icon: Icons.check_circle_outline,
            onPressed: () => Routes.openMyApplications(context),
          ),
        'ineligible' => const OutlineAction(label: 'You don’t meet the requirements', onPressed: null),
        _ => OutlineAction(label: blocker!, onPressed: null),
      };
    }
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(color: AppColors.bg, border: Border(top: BorderSide(color: AppColors.border))),
      child: child,
    );
  }
}

class _ApplySheet extends StatefulWidget {
  const _ApplySheet({required this.opportunity});
  final Opportunity opportunity;

  @override
  State<_ApplySheet> createState() => _ApplySheetState();
}

class _ApplySheetState extends State<_ApplySheet> {
  final _note = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final me = state.myProfile!;
    final o = widget.opportunity;
    final isEvent = o.type == OpportunityType.event;
    Widget attach(IconData icon, String label, bool ok) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Icon(ok ? Icons.check_circle_rounded : Icons.remove_circle_outline, size: 18, color: ok ? AppColors.success : AppColors.inkFaint),
            const SizedBox(width: 8),
            Icon(icon, size: 16, color: AppColors.inkMuted),
            const SizedBox(width: 6),
            Text(label, style: AppText.ui(13.5, color: ok ? AppColors.ink : AppColors.inkFaint)),
          ]),
        );

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isEvent ? 'Register for event' : 'Apply', style: AppText.heading(22)),
          const SizedBox(height: 4),
          Text(o.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.ui(13.5, color: AppColors.inkMuted)),
          const SizedBox(height: 16),
          SurfaceCard(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Avatar(path: me.photo, initials: me.initials, size: 44, gold: me.isVerified),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(me.name, style: AppText.ui(15, weight: FontWeight.w600)),
                  Text('${state.categoryById(me.craftId).singular} · ${me.city}', style: AppText.ui(12.5, color: AppColors.inkMuted)),
                ]),
              ),
            ]),
          ),
          if (!isEvent) ...[
            const SizedBox(height: 14),
            Text('ATTACHED AUTOMATICALLY', style: AppText.tech(10)),
            const SizedBox(height: 8),
            attach(Icons.badge_outlined, 'Profile & contact details', true),
            attach(Icons.photo_library_outlined, 'Portfolio · ${me.portfolio.length} photos', me.portfolio.isNotEmpty),
            attach(Icons.play_circle_outline, me.showreel == null ? 'No showreel on profile' : 'Showreel · ${me.showreel!.title}', me.showreel != null),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(hintText: 'Add a short note to the casting team (optional)'),
            ),
          ],
          const SizedBox(height: 8),
          GoldButton(
            label: isEvent ? 'Confirm registration' : 'Send application',
            loading: _sending,
            onPressed: () async {
              setState(() => _sending = true);
              await state.apply(o.id, note: _note.text);
              if (context.mounted) Navigator.pop(context, true);
            },
          ),
        ]),
      ),
    );
  }
}
