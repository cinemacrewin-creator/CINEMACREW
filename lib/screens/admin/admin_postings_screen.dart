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

/// Admin moderation of auditions, crew calls and events.
class AdminPostingsScreen extends StatefulWidget {
  const AdminPostingsScreen({super.key});

  @override
  State<AdminPostingsScreen> createState() => _AdminPostingsScreenState();
}

class _AdminPostingsScreenState extends State<AdminPostingsScreen> {
  PostingStatus _filter = PostingStatus.pending;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final all = state.allOpportunities;
    final list = all.where((o) => o.status == _filter).toList()..sort((a, b) => b.postedAt.compareTo(a.postedAt));

    return Scaffold(
      appBar: AppBar(title: const Text('Casting calls & events')),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            children: [
              for (final s in PostingStatus.values) ...[
                FilterPill(
                  label: '${s.label} ${all.where((o) => o.status == s).length}',
                  selected: _filter == s,
                  onTap: () => setState(() => _filter = s),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: EmptyState(
                    icon: _filter == PostingStatus.pending ? Icons.done_all : Icons.inbox_outlined,
                    title: _filter == PostingStatus.pending ? 'Review queue is clear' : 'Nothing here',
                    message: 'Member postings waiting for approval appear in “In review”.',
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.paddingOf(context).bottom),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final o = list[i];
                    return SurfaceCard(
                      elevated: true,
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Pressable(
                          onTap: () => Routes.openOpportunity(context, o.id),
                          child: Row(children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(width: 60, height: 60, child: CinemaImage(o.poster, cacheWidth: 60)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                TypeChip(o.type),
                                const SizedBox(height: 4),
                                Text(o.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.ui(14.5, weight: FontWeight.w700)),
                                Text('${o.organiser} · ${o.city} · ${Fmt.ago(o.postedAt)}',
                                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12, color: AppColors.inkMuted)),
                              ]),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 8),
                        Text('Reaches ${state.matchingMemberCount(o)} matching members',
                            style: AppText.ui(12, weight: FontWeight.w600, color: AppColors.inkBlue)),
                        const SizedBox(height: 10),
                        Row(children: [
                          if (o.status != PostingStatus.rejected)
                            Expanded(
                              child: OutlineAction(
                                label: o.status == PostingStatus.live ? 'Close' : 'Reject',
                                height: 40,
                                color: AppColors.danger,
                                borderColor: AppColors.danger.withValues(alpha: 0.35),
                                onPressed: () => state.setPostingStatus(
                                    o.id, o.status == PostingStatus.live ? PostingStatus.closed : PostingStatus.rejected),
                              ),
                            ),
                          if (o.status != PostingStatus.live) ...[
                            if (o.status != PostingStatus.rejected) const SizedBox(width: 10),
                            Expanded(
                              child: GoldButton(
                                label: 'Approve & publish',
                                height: 40,
                                onPressed: () async {
                                  await state.setPostingStatus(o.id, PostingStatus.live);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                      content: Text('Published — delivered to ${state.matchingMemberCount(o)} matching members'),
                                    ));
                                  }
                                },
                              ),
                            ),
                          ],
                        ]),
                      ]),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
