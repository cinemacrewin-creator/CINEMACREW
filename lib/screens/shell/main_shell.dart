import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../state/app_scope.dart';
import '../../widgets/floating_nav.dart';
import '../auditions/auditions_screen.dart';
import '../explore/explore_screen.dart';
import '../my_profile/my_profile_screen.dart';
import '../reels/reels_screen.dart';
import '../reviews/reviews_screen.dart';

/// Bottom padding each tab leaves so the last item clears the nav bar.
const kNavClearance = 32.0;

/// Tab indices.
abstract final class Tabs {
  static const discover = 0, reels = 1, events = 2, reviews = 3, profile = 4;
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = Tabs.discover});
  final int initialTab;

  /// Switch tabs from anywhere inside the shell.
  static void switchTab(BuildContext context, int index) =>
      context.findAncestorStateOfType<_MainShellState>()?._go(index);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialTab;
  final _visited = <int>{};

  static const _items = [
    NavItem('Discover', Icons.explore_outlined, Icons.explore),
    NavItem('Reels', Icons.slow_motion_video_outlined, Icons.slow_motion_video_rounded),
    NavItem('Events', Icons.campaign_outlined, Icons.campaign),
    NavItem('Reviews', Icons.rate_review_outlined, Icons.rate_review),
    NavItem('Profile', Icons.person_outline, Icons.person),
  ];

  void _go(int i) {
    if (i == _index) return;
    setState(() => _index = i);
  }

  Widget _tab(int i) => switch (i) {
        Tabs.discover => const ExploreScreen(),
        Tabs.reels => const ReelsScreen(),
        Tabs.events => const AuditionsScreen(),
        Tabs.reviews => const ReviewsScreen(),
        _ => const MyProfileScreen(),
      };

  @override
  Widget build(BuildContext context) {
    _visited.add(_index);
    final state = context.watchState;
    return PopScope(
      // Android back on another tab returns to Discover before exiting.
      canPop: _index == Tabs.discover,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(Tabs.discover);
      },
      child: Scaffold(
        body: Stack(fit: StackFit.expand, children: [
          for (var i = 0; i < _items.length; i++)
            // Lazily build tabs, keep them alive afterwards, and cross-fade.
            if (_visited.contains(i))
              IgnorePointer(
                ignoring: i != _index,
                child: AnimatedOpacity(
                  opacity: i == _index ? 1 : 0,
                  duration: Motion.medium,
                  curve: Motion.ease,
                  child: TickerMode(enabled: i == _index, child: _tab(i)),
                ),
              ),
        ]),
        bottomNavigationBar: AppNavBar(
          items: _items,
          index: _index,
          onChanged: _go,
          badges: {
            Tabs.events: state.forYou.any((o) => state.myApplicationFor(o.id) == null),
            Tabs.profile: (state.isLoggedIn && state.myProfile == null) || state.unreadCount > 0,
          },
        ),
      ),
    );
  }
}
