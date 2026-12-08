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
import '../../widgets/opportunity_cards.dart';

/// Casting calls / events the signed-in member has posted.
class MyPostingsScreen extends StatelessWidget {
  const MyPostingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final list = state.myPostings;
    return Scaffold(
      appBar: AppBar(title: const Text('My casting calls')),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GoldButton(label: 'Post a casting call', icon: Icons.add_rounded, onPressed: () => Routes.openPostOpportunity(context)),
      ),
      body: list.isEmpty
          ? const Center(
              child: EmptyState(
                icon: Icons.campaign_outlined,
                title: 'Nothing posted yet',
                message: 'Post an audition, crew call or event and it will reach every member who matches.',
              ),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 110 + MediaQuery.paddingOf(context).bottom),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final o = list[i];
                final count = state.applicantCount(o.id);
                final statusColor = switch (o.status) {
                  PostingStatus.pending => AppColors.warning,
                  PostingStatus.live => AppColors.success,
                  PostingStatus.rejected => AppColors.danger,
                  PostingStatus.closed => AppColors.inkMuted,
                };
                return Pressable(
                  onTap: () => Routes.openOpportunity(context, o.id),
                  child: SurfaceCard(
                    elevated: true,
                    padding: const EdgeInsets.all(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        TypeChip(o.type),
                        const SizedBox(width: 8),
                        StatusChip(label: o.status.label, color: statusColor),
                        const Spacer(),
                        Text('Posted ${Fmt.ago(o.postedAt)}', style: AppText.ui(11.5, color: AppColors.inkFaint)),
                      ]),
                      const SizedBox(height: 10),
                      Text(o.title, style: AppText.heading(16, height: 1.25)),
                      const SizedBox(height: 12),
                      Row(children: [
                        _Stat(value: '$count', label: 'Applicants'),
                        _Stat(value: '${state.matchingMemberCount(o)}', label: o.hasRequirements ? 'Matched members' : 'Reach'),
                        _Stat(value: Fmt.shortDate(o.deadline), label: 'Deadline'),
                      ]),
                      if (o.status == PostingStatus.live) ...[
                        const SizedBox(height: 12),
                        OutlineAction(
                          label: 'Review applicants',
                          icon: Icons.groups_2_outlined,
                          height: 42,
                          onPressed: () => Routes.openApplicants(context, o.id),
                        ),
                      ],
                    ]),
                  ),
                );
              },
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: AppText.heading(17)),
          Text(label, style: AppText.ui(11.5, color: AppColors.inkMuted)),
        ]),
      );
}
