import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/opportunity.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import 'my_applications_screen.dart';

/// Organiser view: review applicants and move them through the pipeline.
class ApplicantsScreen extends StatefulWidget {
  const ApplicantsScreen({super.key, required this.opportunityId});
  final String opportunityId;

  @override
  State<ApplicantsScreen> createState() => _ApplicantsScreenState();
}

class _ApplicantsScreenState extends State<ApplicantsScreen> {
  ApplicationStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final o = state.opportunityById(widget.opportunityId);
    if (o == null) return Scaffold(appBar: AppBar());
    final all = state.applicantsFor(o.id);
    final list = _filter == null ? all : all.where((a) => a.status == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Applicants'),
          Text(o.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12, color: AppColors.inkMuted)),
        ]),
      ),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            children: [
              FilterPill(label: 'All ${all.length}', selected: _filter == null, onTap: () => setState(() => _filter = null)),
              for (final s in ApplicationStatus.values) ...[
                const SizedBox(width: 8),
                FilterPill(
                  label: '${s.label} ${all.where((a) => a.status == s).length}',
                  selected: _filter == s,
                  onTap: () => setState(() => _filter = _filter == s ? null : s),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(
                  child: EmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'No applicants here yet',
                    message: 'Matching members have been notified — applications will appear as they come in.',
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.paddingOf(context).bottom),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final a = list[i];
                    final p = state.byId(a.professionalId);
                    if (p == null) return const SizedBox.shrink();
                    final match = state.matchFor(o, p);
                    return SurfaceCard(
                      elevated: true,
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Pressable(
                          onTap: () => Routes.openProfile(context, p.id),
                          child: Row(children: [
                            Avatar(path: p.photo, initials: p.initials, size: 52, gold: p.isVerified),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(p.name, style: AppText.ui(15, weight: FontWeight.w700)),
                                Text(
                                  [state.categoryById(p.craftId).singular, p.city, ?p.playingAgeLabel].join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.ui(12.5, color: AppColors.inkMuted),
                                ),
                                const SizedBox(height: 4),
                                Row(children: [
                                  StatusChip(label: a.status.label, color: applicationColor(a.status)),
                                  const SizedBox(width: 6),
                                  if (match.eligible)
                                    const StatusChip(label: 'Matches', color: AppColors.success, icon: Icons.bolt_rounded),
                                ]),
                              ]),
                            ),
                            Text(Fmt.ago(a.appliedAt), style: AppText.ui(11.5, color: AppColors.inkFaint)),
                          ]),
                        ),
                        if (a.note.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
                            child: Text('“${a.note}”', style: AppText.ui(13, color: AppColors.inkMuted)),
                          ),
                        ],
                        const SizedBox(height: 12),
                        _Actions(applicationId: a.id, status: a.status),
                      ]),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.applicationId, required this.status});
  final String applicationId;
  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final state = context.readState;
    Future<void> move(ApplicationStatus s, String msg) async {
      await state.setApplicationStatus(applicationId, s);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(msg),
            action: SnackBarAction(label: 'Undo', onPressed: () => state.setApplicationStatus(applicationId, status)),
          ));
      }
    }

    final (next, label, msg) = switch (status) {
      ApplicationStatus.applied => (ApplicationStatus.shortlisted, 'Shortlist', 'Shortlisted — applicant notified'),
      ApplicationStatus.shortlisted => (ApplicationStatus.auditionCall, 'Audition call', 'Audition call sent'),
      ApplicationStatus.auditionCall => (ApplicationStatus.selected, 'Select', 'Selected — applicant notified'),
      _ => (null, '', ''),
    };
    if (next == null) {
      return Row(children: [
        Icon(status == ApplicationStatus.selected ? Icons.celebration_outlined : Icons.block, size: 16, color: AppColors.inkMuted),
        const SizedBox(width: 6),
        Text(status == ApplicationStatus.selected ? 'Selected for this role' : 'Not selected',
            style: AppText.ui(13, color: AppColors.inkMuted)),
        const Spacer(),
        LinkText('Reopen', size: 13, onTap: () => move(ApplicationStatus.shortlisted, 'Moved back to shortlist')),
      ]);
    }
    return Row(children: [
      Expanded(
        child: OutlineAction(
          label: 'Decline',
          height: 40,
          color: AppColors.danger,
          borderColor: AppColors.danger.withValues(alpha: 0.35),
          onPressed: () => move(ApplicationStatus.notSelected, 'Applicant declined'),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(child: GoldButton(label: label, height: 40, onPressed: () => move(next, msg))),
    ]);
  }
}
