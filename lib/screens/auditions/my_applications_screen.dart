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

Color applicationColor(ApplicationStatus s) => switch (s) {
      ApplicationStatus.applied => AppColors.inkBlue,
      ApplicationStatus.shortlisted => AppColors.brandText,
      ApplicationStatus.auditionCall => AppColors.inkViolet,
      ApplicationStatus.selected => AppColors.success,
      ApplicationStatus.notSelected => AppColors.inkMuted,
    };

class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final apps = state.myApplications;
    return Scaffold(
      appBar: AppBar(title: const Text('My applications')),
      body: apps.isEmpty
          ? Center(
              child: EmptyState(
                icon: Icons.assignment_outlined,
                title: 'No applications yet',
                message: 'Apply to auditions and crew calls — you can follow every step here.',
                action: GoldButton(label: 'Browse auditions', expand: false, onPressed: () => Navigator.pop(context)),
              ),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
              itemCount: apps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final a = apps[i];
                final o = state.opportunityById(a.opportunityId);
                if (o == null) return const SizedBox.shrink();
                return Pressable(
                  onTap: () => Routes.openOpportunity(context, o.id),
                  child: SurfaceCard(
                    elevated: true,
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(width: 64, height: 64, child: CinemaImage(o.poster, cacheWidth: 64)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(o.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(14.5, weight: FontWeight.w700)),
                          Text(o.organiser, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, color: AppColors.inkMuted)),
                          const SizedBox(height: 6),
                          Row(children: [
                            o.type == OpportunityType.event
                                ? const StatusChip(label: 'Registered', color: AppColors.success)
                                : StatusChip(label: a.status.label, color: applicationColor(a.status)),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text('Updated ${Fmt.ago(a.updatedAt)}',
                                  overflow: TextOverflow.ellipsis, style: AppText.ui(11.5, color: AppColors.inkFaint)),
                            ),
                          ]),
                        ]),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.inkFaint),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}
