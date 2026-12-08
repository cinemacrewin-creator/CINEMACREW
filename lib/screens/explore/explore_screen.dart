import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/validators.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../widgets/professional_cards.dart';
import '../shell/main_shell.dart';

/// Discover tab (first tab): city + notifications, search, featured
/// professionals and all 24 crafts as BookMyShow-style poster tiles.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  Future<void> _pickCity(BuildContext context) async {
    final state = context.readState;
    final v = await showOptionSheet(
      context,
      title: 'Choose your city',
      options: ['__all', ...kIndianCities],
      label: (c) => c == '__all' ? 'All of India' : c,
      icon: (c) => c == '__all' ? Icons.public : Icons.location_city_outlined,
      selected: state.homeCity ?? '__all',
    );
    if (v != null) state.setHomeCity(v == '__all' ? null : v);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    if (!state.isLoaded) return const PageSkeleton();
    final user = state.user;
    final city = state.homeCity;
    final cats = state.categories;
    // Featured people, chosen city first.
    final featured = [
      ...state.featured.where((p) => city == null || p.city == city),
      ...state.featured.where((p) => city != null && p.city != city),
    ];

    return SafeArea(
      bottom: false,
      child: CustomScrollView(slivers: [
        // City selector + notifications
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(children: [
              Expanded(
                child: Pressable(
                  onTap: () => _pickCity(context),
                  borderRadius: 10,
                  child: Row(children: [
                    const Icon(Icons.location_on_rounded, color: AppColors.brandDeep, size: 22),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Flexible(
                            child: Text(city ?? 'All of India', overflow: TextOverflow.ellipsis, style: AppText.heading(17)),
                          ),
                          const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                        ]),
                        Text(
                          user == null ? 'Browsing as guest' : '${Fmt.greeting()}, ${user.firstName}',
                          style: AppText.ui(12, color: AppColors.inkMuted),
                        ),
                      ]),
                    ),
                  ]),
                ),
              ),
              if (state.isLoggedIn)
                Stack(clipBehavior: Clip.none, children: [
                  RoundIconButton(
                    icon: Icons.notifications_none_rounded,
                    tooltip: 'Notifications',
                    onPressed: () => Routes.openNotifications(context),
                  ),
                  if (state.unreadCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(10)),
                        child: Text('${state.unreadCount}', style: AppText.ui(10, weight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                ])
              else
                GoldButton(label: 'Login', expand: false, pill: true, height: 36, onPressed: () => Routes.openLogin(context)),
            ]),
          ),
        ),
        // Title + search
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Discover', style: AppText.heading(28, weight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('${state.directory.length} professionals across ${cats.length} film crafts',
                  style: AppText.ui(13.5, color: AppColors.inkMuted)),
              const SizedBox(height: 14),
              SearchField(
                hint: 'Search actors, DOPs, editors, cities…',
                onTap: () => Routes.openListing(context, city: city, focusSearch: true),
              ),
            ]),
          ),
        ),
        // Featured professionals
        if (featured.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SectionHeader(
                title: 'Featured professionals',
                eyebrow: city == null ? 'Curated this week' : 'Curated this week · $city first',
                action: 'See all',
                onAction: () => Routes.openListing(context),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 250,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: featured.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) => FeatureProfileCard(pro: featured[i], width: 150),
              ),
            ),
          ),
        ],
        // Crafts
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SectionHeader(
              title: 'Browse by craft',
              eyebrow: '${cats.length} departments',
              action: 'All people',
              onAction: () => Routes.openListing(context, city: city),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 10,
              childAspectRatio: 0.56,
            ),
            itemCount: cats.length,
            itemBuilder: (_, i) => CategoryTile(
              category: cats[i],
              index: i,
              count: state.countInCategory(cats[i].id),
              cover: state.coverFor(cats[i].id),
              onTap: () => Routes.openListing(context, craftId: cats[i].id, city: city),
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(padding: EdgeInsets.fromLTRB(16, 24, 16, kNavClearance), child: DemoRibbon()),
        ),
      ]),
    );
  }
}
