import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/opportunity.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../widgets/opportunity_cards.dart';
import '../shell/main_shell.dart';

/// Auditions & Events tab.
class AuditionsScreen extends StatefulWidget {
  const AuditionsScreen({super.key});

  @override
  State<AuditionsScreen> createState() => _AuditionsScreenState();
}

enum _When {
  any('Any date', null),
  week('This week', 7),
  month('This month', 31);

  const _When(this.label, this.days);
  final String label;
  final int? days;
}

class _AuditionsScreenState extends State<AuditionsScreen> {
  String _q = '';
  OpportunityType? _type;
  String? _city;
  String? _craftId;
  _When _when = _When.any;

  bool get _filtered => _q.isNotEmpty || _type != null || _city != null || _craftId != null || _when != _When.any;

  void _reset() => setState(() {
        _q = '';
        _type = null;
        _city = null;
        _craftId = null;
        _when = _When.any;
      });

  Future<void> _pickCity() async {
    final state = context.readState;
    final v = await showOptionSheet(context,
        title: 'City',
        options: ['__all', ...state.opportunityCities],
        label: (c) => c == '__all' ? 'All cities' : c,
        icon: (_) => Icons.place_outlined,
        selected: _city ?? '__all');
    if (v != null) setState(() => _city = v == '__all' ? null : v);
  }

  Future<void> _pickCraft() async {
    final state = context.readState;
    final v = await showOptionSheet(context,
        title: 'Craft',
        options: ['__all', ...state.categories.map((c) => c.id)],
        label: (id) => id == '__all' ? 'All crafts' : state.categoryById(id).name,
        icon: (id) => id == '__all' ? Icons.apps : state.categoryById(id).icon,
        selected: _craftId ?? '__all');
    if (v != null) setState(() => _craftId = v == '__all' ? null : v);
  }

  Future<void> _pickWhen() async {
    final v = await showOptionSheet(context,
        title: 'Date',
        options: _When.values.map((w) => w.name).toList(),
        label: (n) => _When.values.byName(n).label,
        icon: (_) => Icons.calendar_today_outlined,
        selected: _when.name);
    if (v != null) setState(() => _when = _When.values.byName(v));
  }

  void _post() {
    final state = context.readState;
    if (!state.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Log in to post a casting call')));
      Routes.openLogin(context);
      return;
    }
    Routes.openPostOpportunity(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    if (!state.isLoaded) return const PageSkeleton();

    final results = state.searchOpportunities(
      query: _q,
      type: _type,
      city: _city,
      craftId: _craftId,
      withinDays: _when.days,
    );
    final forYou = state.forYou;
    final loggedIn = state.isLoggedIn;

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('Events & Auditions', style: AppText.heading(26, weight: FontWeight.w800))),
                GoldButton(label: 'Post', icon: Icons.add_rounded, expand: false, pill: true, height: 38, onPressed: _post),
              ]),
              const SizedBox(height: 4),
              Text('Casting calls, crew jobs and industry events.', style: AppText.ui(14, color: AppColors.inkMuted)),
              const SizedBox(height: 16),
              SearchField(hint: 'Search roles, production houses, cities', onChanged: (v) => setState(() => _q = v)),
            ]),
          ),
        ),
      ),
      // Type tabs
      SliverToBoxAdapter(
        child: SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            children: [
              FilterPill(label: 'All', selected: _type == null, onTap: () => setState(() => _type = null)),
              for (final t in OpportunityType.values) ...[
                const SizedBox(width: 8),
                FilterPill(
                  label: t.plural,
                  icon: typeStyle(t).$1,
                  selected: _type == t,
                  onTap: () => setState(() => _type = _type == t ? null : t),
                ),
              ],
            ],
          ),
        ),
      ),
      // Filters (idea 6)
      SliverToBoxAdapter(
        child: SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            children: [
              _FilterButton(label: _city ?? 'City', active: _city != null, onTap: _pickCity),
              const SizedBox(width: 8),
              _FilterButton(
                label: _craftId == null ? 'Craft' : state.categoryById(_craftId!).name,
                active: _craftId != null,
                onTap: _pickCraft,
              ),
              const SizedBox(width: 8),
              _FilterButton(label: _when == _When.any ? 'Date' : _when.label, active: _when != _When.any, onTap: _pickWhen),
              if (_filtered) ...[
                const SizedBox(width: 8),
                Center(child: LinkText('Clear all', size: 13, onTap: _reset)),
              ],
            ],
          ),
        ),
      ),
      // Shortcuts + For you (only when not filtering)
      if (!_filtered && loggedIn) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              Expanded(
                child: _Shortcut(
                  icon: Icons.assignment_turned_in_outlined,
                  tint: AppColors.tintBlue,
                  ink: AppColors.inkBlue,
                  title: 'My applications',
                  value: '${state.myApplications.length}',
                  onTap: () => Routes.openMyApplications(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Shortcut(
                  icon: Icons.campaign_outlined,
                  tint: AppColors.brandTint,
                  ink: AppColors.brandText,
                  title: 'My casting calls',
                  value: '${state.myPostings.length}',
                  onTap: () => Routes.openMyPostings(context),
                ),
              ),
            ]),
          ),
        ),
        if (forYou.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SectionHeader(
                title: 'For you',
                eyebrow: 'Matched to your craft, age, language and experience',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 270,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: forYou.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) => OpportunityPosterCard(opportunity: forYou[i]),
              ),
            ),
          ),
        ] else if (state.myProfile == null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: SurfaceCard(
                color: AppColors.brandTint,
                borderColor: AppColors.brandTint,
                child: Row(children: [
                  const Icon(Icons.bolt_rounded, color: AppColors.brandDeep),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Create your profile to get auditions matched to you.',
                        style: AppText.ui(13.5, weight: FontWeight.w500)),
                  ),
                  LinkText('Create', onTap: () => MainShell.switchTab(context, Tabs.profile)),
                ]),
              ),
            ),
          ),
      ],
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: SectionHeader(
            title: _filtered ? 'Results' : 'All open',
            eyebrow: '${results.length} ${results.length == 1 ? 'posting' : 'postings'} accepting applications',
          ),
        ),
      ),
      if (results.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.event_busy_outlined,
            title: 'Nothing matches yet',
            message: 'Try a different city, craft or date — new casting calls are posted every day.',
            action: _filtered ? OutlineAction(label: 'Clear filters', expand: false, onPressed: _reset) : null,
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => OpportunityCard(opportunity: results[i]),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: kNavClearance)),
    ]);
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      FilterPill(label: label, selected: active, trailingIcon: Icons.keyboard_arrow_down_rounded, onTap: onTap);
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.tint,
    required this.ink,
    required this.title,
    required this.value,
    required this.onTap,
  });
  final IconData icon;
  final Color tint;
  final Color ink;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: SurfaceCard(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: ink, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(value, style: AppText.heading(18)),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12, color: AppColors.inkMuted)),
              ]),
            ),
          ]),
        ),
      );
}
