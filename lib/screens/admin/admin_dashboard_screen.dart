import 'package:flutter/material.dart';

import '../reviews/reviews_screen.dart';
import '../../core/format.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/professional.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../widgets/professional_cards.dart';
import 'admin_professionals_screen.dart';
import 'admin_widgets.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    if (!state.isLoaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (!state.isAdmin) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.lock_outline,
          title: 'Admin access required',
          message: 'Sign in with an admin account to manage the platform.',
          action: GoldButton(label: 'Admin login', expand: false, onPressed: () => Routes.openAdminLogin(context)),
        ),
      );
    }

    final pending = state.allProfessionals.where((p) => p.status == ProfileStatus.pending).toList()
      ..sort((a, b) => b.joinedAt.compareTo(a.joinedAt));
    final cats = state.allCategories;
    final activeCats = cats.where((c) => c.isActive).length;

    // Professionals per craft (approved only), top 6.
    final byCraft = <String, int>{};
    for (final p in state.directory) {
      byCraft[p.craftId] = (byCraft[p.craftId] ?? 0) + 1;
    }
    final top = byCraft.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxV = top.isEmpty ? 1 : top.first.value;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Admin Dashboard'),
          MonoLabel('${state.user!.name} · ${Fmt.greeting()}', color: AppColors.brandText, size: 9.5),
        ]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlineAction(
              label: 'Logout',
              icon: Icons.logout,
              expand: false,
              pill: true,
              height: 36,
              color: AppColors.danger,
              borderColor: AppColors.danger.withValues(alpha: 0.4),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Log out of admin?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Log out', style: TextStyle(color: AppColors.danger)),
                      ),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  await context.readState.logout();
                  if (context.mounted) Routes.goWelcome(context);
                }
              },
            ),
          ),
        ],
      ),
      body: ListView(padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom), children: [
        const DemoRibbon(text: 'Admin actions update the demo app instantly (in memory only)'),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.35,
          children: [
            KpiTile(
              label: 'Registered professionals',
              value: '${state.totalProfessionals}',
              icon: Icons.groups_outlined,
              onTap: () => Routes.openAdminProfessionals(context),
            ),
            KpiTile(
              label: 'Pending approvals',
              value: '${state.pendingCount}',
              icon: Icons.hourglass_top_rounded,
              highlight: state.pendingCount > 0,
              onTap: () => Routes.openAdminProfessionals(context, filter: AdminFilter.pending),
            ),
            KpiTile(
              label: 'Approved profiles',
              value: '${state.approvedCount}',
              icon: Icons.verified_outlined,
              onTap: () => Routes.openAdminProfessionals(context, filter: AdminFilter.approved),
            ),
            KpiTile(
              label: 'Featured professionals',
              value: '${state.featuredCount}',
              icon: Icons.star_outline_rounded,
              onTap: () => Routes.openAdminProfessionals(context, filter: AdminFilter.featured),
            ),
            KpiTile(
              label: 'Total categories',
              value: '${cats.length}',
              caption: '$activeCats active',
              icon: Icons.category_outlined,
              onTap: () => Routes.openAdminCategories(context),
            ),
            KpiTile(
              label: 'Rejected',
              value: '${state.rejectedCount}',
              icon: Icons.block_outlined,
              onTap: () => Routes.openAdminProfessionals(context, filter: AdminFilter.rejected),
            ),
            KpiTile(
              label: 'Casting calls in review',
              value: '${state.pendingPostings.length}',
              icon: Icons.campaign_outlined,
              highlight: state.pendingPostings.isNotEmpty,
              onTap: () => Routes.openAdminPostings(context),
            ),
            KpiTile(
              label: 'Live postings',
              value: '${state.openOpportunities.length}',
              icon: Icons.event_available_outlined,
              onTap: () => Routes.openAdminPostings(context),
            ),
          ],
        ),
        const SizedBox(height: 28),
        // ---- approvals queue
        Row(children: [
          Text('Approval queue', style: AppText.heading(19)),
          const Spacer(),
          if (pending.isNotEmpty)
            LinkText('View all', size: 13, color: AppColors.inkMuted,
                onTap: () => Routes.openAdminProfessionals(context, filter: AdminFilter.pending)),
        ]),
        const SizedBox(height: 12),
        if (pending.isEmpty)
          SurfaceCard(
            child: Row(children: [
              const Icon(Icons.done_all, color: AppColors.success),
              const SizedBox(width: 12),
              Expanded(child: Text('All caught up — no profiles awaiting review.', style: AppText.ui(14, color: AppColors.inkMuted))),
            ]),
          )
        else
          for (final p in pending.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _QueueCard(pro: p),
            ),
        const SizedBox(height: 20),
        // ---- by craft
        Text('Directory by craft', style: AppText.heading(19)),
        const SizedBox(height: 12),
        SurfaceCard(
          child: Column(children: [
            for (final e in top.take(6))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  SizedBox(
                    width: 120,
                    child: Text(state.categoryById(e.key).name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, color: AppColors.inkMuted)),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, c) => Align(
                        alignment: Alignment.centerLeft,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: e.value / maxV),
                          duration: const Duration(milliseconds: 800),
                          curve: const Cubic(0.22, 1, 0.36, 1),
                          builder: (_, v, _) => Container(
                            width: c.maxWidth * v,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.brandText,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(width: 18, child: Text('${e.value}', textAlign: TextAlign.right, style: AppText.tech(11, color: AppColors.ink))),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 28),
        // ---- recent registrations
        Text('Recent registrations', style: AppText.heading(19)),
        const SizedBox(height: 12),
        for (final p in state.recentRegistrations)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ProfessionalRowTile(
              pro: p,
              subtitle: '${state.categoryById(p.craftId).singular} · ${Fmt.ago(p.joinedAt)}',
              trailing: StatusPill(p.status),
            ),
          ),
        const SizedBox(height: 20),
        // ---- management
        Text('Management', style: AppText.heading(19)),
        const SizedBox(height: 12),
        _NavTile(
          icon: Icons.manage_accounts_outlined,
          title: 'Manage professionals',
          subtitle: 'Approve, reject, feature and verify profiles',
          onTap: () => Routes.openAdminProfessionals(context),
        ),
        const SizedBox(height: 8),
        _NavTile(
          icon: Icons.star_outline_rounded,
          title: 'Featured profiles',
          subtitle: 'Mark or unmark profiles for the home carousel',
          onTap: () => Routes.openAdminProfessionals(context, filter: AdminFilter.featured),
        ),
        const SizedBox(height: 8),
        _NavTile(
          icon: Icons.category_outlined,
          title: 'Manage categories',
          subtitle: 'Rename, hide or add craft categories',
          onTap: () => Routes.openAdminCategories(context),
        ),
        const SizedBox(height: 8),
        _NavTile(
          icon: Icons.campaign_outlined,
          title: 'Casting calls & events',
          subtitle: 'Approve member postings before they reach matching members',
          onTap: () => Routes.openAdminPostings(context),
        ),
        const SizedBox(height: 8),
        _NavTile(
          icon: Icons.rate_review_outlined,
          title: 'Movie reviews',
          subtitle: 'Write movie reviews and remove inappropriate ones',
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReviewsScreen(standalone: true))),
        ),
      ]),
    );
  }
}

class _QueueCard extends StatelessWidget {
  const _QueueCard({required this.pro});
  final Professional pro;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Row(children: [
          Avatar(path: pro.photo, initials: pro.initials, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(pro.name, style: AppText.ui(15, weight: FontWeight.w600)),
              Text('${state.categoryById(pro.craftId).singular} · ${pro.city} · ${pro.experienceYears} yrs',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, color: AppColors.inkMuted)),
              const SizedBox(height: 4),
              MonoLabel('Submitted ${Fmt.ago(pro.joinedAt)}', size: 9.5),
            ]),
          ),
          IconButton(
            tooltip: 'Preview',
            icon: const Icon(Icons.visibility_outlined, color: AppColors.inkMuted),
            onPressed: () => Routes.openProfile(context, pro.id),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: OutlineAction(
              label: 'Reject',
              height: 40,
              color: AppColors.danger,
              borderColor: AppColors.danger.withValues(alpha: 0.4),
              onPressed: () => AdminActions.setStatus(context, state, pro, ProfileStatus.rejected),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GoldButton(
              label: 'Approve',
              height: 40,
              onPressed: () => AdminActions.setStatus(context, state, pro, ProfileStatus.approved),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: SurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(icon, color: AppColors.brandText),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.ui(15, weight: FontWeight.w600)),
                Text(subtitle, style: AppText.ui(12.5, color: AppColors.inkMuted)),
              ]),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkFaint),
          ]),
        ),
      );
}
