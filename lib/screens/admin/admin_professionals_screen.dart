import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/professional.dart';
import '../../state/app_scope.dart';
import '../../state/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import 'admin_widgets.dart';

enum AdminFilter { all, pending, approved, rejected, featured }

extension on AdminFilter {
  String get label => switch (this) {
        AdminFilter.all => 'All',
        AdminFilter.pending => 'Pending',
        AdminFilter.approved => 'Approved',
        AdminFilter.rejected => 'Rejected',
        AdminFilter.featured => 'Featured',
      };

  bool test(Professional p) => switch (this) {
        AdminFilter.all => true,
        AdminFilter.pending => p.status == ProfileStatus.pending,
        AdminFilter.approved => p.status == ProfileStatus.approved,
        AdminFilter.rejected => p.status == ProfileStatus.rejected,
        AdminFilter.featured => p.isFeatured && p.isApproved,
      };
}

class AdminProfessionalsScreen extends StatefulWidget {
  const AdminProfessionalsScreen({super.key, this.initialFilter = AdminFilter.all});
  final AdminFilter initialFilter;

  @override
  State<AdminProfessionalsScreen> createState() => _AdminProfessionalsScreenState();
}

class _AdminProfessionalsScreenState extends State<AdminProfessionalsScreen> {
  late AdminFilter _filter = widget.initialFilter;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final all = state.allProfessionals;
    final q = _q.toLowerCase();
    final list = all
        .where(_filter.test)
        .where((p) => q.isEmpty || p.name.toLowerCase().contains(q) || state.categoryById(p.craftId).name.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) {
        // Pending first, then newest.
        final s = a.status.index.compareTo(b.status.index);
        return s != 0 ? s : b.joinedAt.compareTo(a.joinedAt);
      });

    return Scaffold(
      appBar: AppBar(title: Text(_filter == AdminFilter.featured ? 'Featured profiles' : 'Manage professionals')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: SearchField(hint: 'Search by name or craft', onChanged: (v) => setState(() => _q = v)),
        ),
        SizedBox(
          height: 60,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              for (final f in AdminFilter.values) ...[
                FilterPill(
                  label: '${f.label} ${all.where(f.test).length}',
                  selected: _filter == f,
                  onTap: () => setState(() => _filter = f),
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
                    icon: _filter == AdminFilter.pending ? Icons.done_all : Icons.person_search_outlined,
                    title: _filter == AdminFilter.pending ? 'Queue is clear' : 'No profiles here',
                    message: _filter == AdminFilter.pending
                        ? 'Every submitted profile has been reviewed.'
                        : 'Try another filter or search term.',
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 32 + MediaQuery.paddingOf(context).bottom),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _ManageCard(pro: list[i], state: state),
                ),
        ),
      ]),
    );
  }
}

class _ManageCard extends StatelessWidget {
  const _ManageCard({required this.pro, required this.state});
  final Professional pro;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final craft = state.categoryById(pro.craftId);
    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Row(children: [
          Pressable(
            onTap: () => Routes.openProfile(context, pro.id),
            borderRadius: 30,
            child: Avatar(path: pro.photo, initials: pro.initials, size: 48, gold: pro.isVerified),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(pro.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(15, weight: FontWeight.w600))),
                if (pro.isFeatured) ...[const SizedBox(width: 6), const Icon(Icons.star_rounded, size: 16, color: AppColors.brandDeep)],
                if (pro.isUserCreated) ...[const SizedBox(width: 6), const MonoLabel('User', color: AppColors.brandText, size: 9)],
              ]),
              Text('${craft.singular} · ${pro.city}',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, color: AppColors.inkMuted)),
              const SizedBox(height: 6),
              StatusPill(pro.status),
            ]),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.inkMuted),
            onSelected: (v) {
              switch (v) {
                case 'view':
                  Routes.openProfile(context, pro.id);
                case 'verify':
                  state.toggleVerified(pro.id);
                case 'pending':
                  state.setStatus(pro.id, ProfileStatus.pending);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'view', child: Text('View profile')),
              PopupMenuItem(value: 'verify', child: Text(pro.isVerified ? 'Remove guild badge' : 'Mark guild verified')),
              if (pro.status != ProfileStatus.pending) const PopupMenuItem(value: 'pending', child: Text('Move back to pending')),
            ],
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          if (pro.status != ProfileStatus.rejected)
            Expanded(
              child: OutlineAction(
                label: 'Reject',
                height: 38,
                color: AppColors.danger,
                borderColor: AppColors.danger.withValues(alpha: 0.4),
                onPressed: () => AdminActions.setStatus(context, state, pro, ProfileStatus.rejected),
              ),
            ),
          if (pro.status != ProfileStatus.approved) ...[
            if (pro.status != ProfileStatus.rejected) const SizedBox(width: 8),
            Expanded(
              child: GoldButton(
                label: 'Approve',
                height: 38,
                onPressed: () => AdminActions.setStatus(context, state, pro, ProfileStatus.approved),
              ),
            ),
          ],
          if (pro.status == ProfileStatus.approved) ...[
            const SizedBox(width: 8),
            Expanded(
              child: OutlineAction(
                label: pro.isFeatured ? 'Unfeature' : 'Feature',
                icon: pro.isFeatured ? Icons.star_rounded : Icons.star_outline_rounded,
                height: 38,
                color: pro.isFeatured ? AppColors.brand : AppColors.ink,
                borderColor: pro.isFeatured ? AppColors.brand.withValues(alpha: 0.6) : AppColors.border,
                onPressed: () => AdminActions.toggleFeatured(context, state, pro),
              ),
            ),
          ],
        ]),
      ]),
    );
  }
}
