import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/professional.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../widgets/professional_cards.dart';

/// Professional Listing with craft / city / experience / name filters.
class ListingScreen extends StatefulWidget {
  const ListingScreen({super.key, this.craftId, this.city, this.query, this.focusSearch = false});
  final String? craftId;
  final String? city;
  final String? query;
  final bool focusSearch;

  @override
  State<ListingScreen> createState() => _ListingScreenState();
}

class _ListingScreenState extends State<ListingScreen> {
  late final _search = TextEditingController(text: widget.query ?? '');
  late String? _craftId = widget.craftId;
  late String? _city = widget.city;
  ExperienceBand _band = ExperienceBand.any;
  PeopleFilter _who = PeopleFilter.all;
  bool _grid = true; // poster tiles by default (BookMyShow-style)

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int get _activeFilters =>
      [_craftId != null, _city != null, _band != ExperienceBand.any, _who != PeopleFilter.all].where((b) => b).length;

  void _reset() => setState(() {
        _craftId = null;
        _city = null;
        _band = ExperienceBand.any;
        _who = PeopleFilter.all;
        _search.clear();
      });

  Future<void> _pickCraft() async {
    final state = context.readState;
    final v = await showOptionSheet(
      context,
      title: 'Filter by craft',
      options: ['__all', ...state.categories.map((c) => c.id)],
      label: (id) => id == '__all' ? 'All crafts' : state.categoryById(id).name,
      icon: (id) => id == '__all' ? Icons.apps : state.categoryById(id).icon,
      selected: _craftId ?? '__all',
    );
    if (v != null) setState(() => _craftId = v == '__all' ? null : v);
  }

  Future<void> _pickCity() async {
    final state = context.readState;
    final v = await showOptionSheet(
      context,
      title: 'Filter by city',
      options: ['__all', ...state.cities],
      label: (c) => c == '__all' ? 'All cities' : c,
      icon: (_) => Icons.place_outlined,
      selected: _city ?? '__all',
    );
    if (v != null) setState(() => _city = v == '__all' ? null : v);
  }

  Future<void> _pickExperience() async {
    final v = await showOptionSheet(
      context,
      title: 'Experience',
      options: ExperienceBand.values.map((b) => b.name).toList(),
      label: (n) => ExperienceBand.values.byName(n).label,
      icon: (_) => Icons.timelapse,
      selected: _band.name,
    );
    if (v != null) setState(() => _band = ExperienceBand.values.byName(v));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final results = state.search(query: _search.text, craftId: _craftId, city: _city, band: _band, who: _who);
    int countFor(PeopleFilter f) =>
        state.search(query: _search.text, craftId: _craftId, city: _city, band: _band, who: f).length;
    final craft = _craftId == null ? null : state.categoryById(_craftId!);

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: craft == null ? null : 150,
              // Craft listings get a dark photo header; plain listings stay light.
              backgroundColor: craft == null ? AppColors.bg : AppColors.shade,
              foregroundColor: craft == null ? AppColors.ink : AppColors.onMedia,
              systemOverlayStyle: craft == null ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
              title: Text(
                craft?.name ?? (_city != null ? 'Professionals in $_city' : 'All professionals'),
                style: AppText.heading(18, color: craft == null ? AppColors.ink : AppColors.onMedia),
              ),
              actions: [
                RoundIconButton(
                  icon: _grid ? Icons.view_agenda_outlined : Icons.grid_view,
                  translucent: craft != null,
                  tooltip: _grid ? 'List view' : 'Grid view',
                  onPressed: () => setState(() => _grid = !_grid),
                ),
                const SizedBox(width: 16),
              ],
              flexibleSpace: craft == null
                  ? null
                  : FlexibleSpaceBar(
                      collapseMode: CollapseMode.parallax,
                      background: Stack(fit: StackFit.expand, children: [
                        ColorFiltered(
                          colorFilter: const ColorFilter.mode(Color(0x990A0A0C), BlendMode.darken),
                          child: CinemaImage(craft.cover),
                        ),
                        const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.imageScrim)),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 14,
                          child: Row(children: [
                            Icon(craft.icon, color: AppColors.brand, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: MonoLabel(craft.blurb, color: AppColors.onMedia)),
                          ]),
                        ),
                      ]),
                    ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SearchField(
                  controller: _search,
                  autofocus: widget.focusSearch,
                  hint: 'Search by name, skill or city',
                  onChanged: (_) => setState(() {}),
                  trailing: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(_search.clear),
                        ),
                ),
              ),
            ),
            // Who: All · Male · Female · Children
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    for (final f in PeopleFilter.values)
                      Expanded(
                        child: Pressable(
                          onTap: () => setState(() => _who = f),
                          borderRadius: 10,
                          child: AnimatedContainer(
                            duration: Motion.medium,
                            curve: Motion.ease,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _who == f ? AppColors.surface : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _who == f ? AppColors.softShadow : null,
                            ),
                            child: Column(children: [
                              Text(f.label,
                                  style: AppText.ui(13, weight: _who == f ? FontWeight.w700 : FontWeight.w500,
                                      color: _who == f ? AppColors.ink : AppColors.inkMuted)),
                              Text('${countFor(f)}', style: AppText.ui(11, color: AppColors.inkFaint)),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    FilterPill(
                      label: craft?.singular ?? 'Craft',
                      icon: Icons.movie_filter_outlined,
                      trailingIcon: Icons.expand_more,
                      selected: _craftId != null,
                      onTap: _pickCraft,
                    ),
                    const SizedBox(width: 8),
                    FilterPill(
                      label: _city ?? 'City',
                      icon: Icons.place_outlined,
                      trailingIcon: Icons.expand_more,
                      selected: _city != null,
                      onTap: _pickCity,
                    ),
                    const SizedBox(width: 8),
                    FilterPill(
                      label: _band == ExperienceBand.any ? 'Experience' : _band.label,
                      icon: Icons.timelapse,
                      trailingIcon: Icons.expand_more,
                      selected: _band != ExperienceBand.any,
                      onTap: _pickExperience,
                    ),
                    if (_activeFilters > 0 || _search.text.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      FilterPill(label: 'Clear', icon: Icons.close, selected: false, onTap: _reset),
                    ],
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: AnimatedSwitcher(
                  duration: Motion.fast,
                  child: MonoLabel(
                    '${results.length} result${results.length == 1 ? '' : 's'}',
                    key: ValueKey(results.length),
                  ),
                ),
              ),
            ),
            if (results.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.person_search_outlined,
                  title: 'No professionals found',
                  message: craft != null && _activeFilters == 1 && _search.text.isEmpty
                      ? 'No ${craft.name.toLowerCase()} are listed yet. Check back soon — new profiles are reviewed daily.'
                      : 'Try removing a filter or searching for a different name.',
                  action: _activeFilters > 0 || _search.text.isNotEmpty
                      ? OutlineAction(label: 'Clear filters', expand: false, onPressed: _reset)
                      : null,
                ),
              )
            else if (_grid)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.56,
                  ),
                  itemCount: results.length,
                  itemBuilder: (_, i) => LayoutBuilder(
                    builder: (_, c) => FeatureProfileCard(pro: results[i], width: c.maxWidth),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => ProfessionalListCard(pro: results[i]),
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 32)),
          ],
        ),
      ),
    );
  }
}
