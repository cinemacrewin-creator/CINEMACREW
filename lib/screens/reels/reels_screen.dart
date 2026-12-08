import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/professional.dart';
import '../../services/media_service.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/media.dart';
import 'reels_feed.dart';

/// Reels tab: every member's reels, filtered by craft (top chips) and by
/// gender / children / city (filter sheet).
class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  String? _craftId;
  PeopleFilter _who = PeopleFilter.all;
  String? _city;
  int _feedVersion = 0; // bump to rebuild the feed from the top

  int get _extraFilters => (_who != PeopleFilter.all ? 1 : 0) + (_city != null ? 1 : 0);

  Future<void> _openFilters() async {
    final state = context.readState;
    final cities = (state.reels.map((r) => state.byId(r.professionalId)?.city).whereType<String>().toSet().toList())..sort();
    var who = _who;
    String? city = _city;
    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Filter reels', style: AppText.heading(20)),
              const SizedBox(height: 16),
              Text('WHO', style: AppText.tech(10.5)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final f in PeopleFilter.values)
                  _SheetChip(label: f.label, selected: who == f, onTap: () => set(() => who = f)),
              ]),
              const SizedBox(height: 18),
              Text('CITY', style: AppText.tech(10.5)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _SheetChip(label: 'All cities', selected: city == null, onTap: () => set(() => city = null)),
                for (final c in cities) _SheetChip(label: c, selected: city == c, onTap: () => set(() => city = c)),
              ]),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(
                  child: OutlineAction(
                    label: 'Reset',
                    onPressed: () => set(() {
                      who = PeopleFilter.all;
                      city = null;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: GoldButton(label: 'Show reels', onPressed: () => Navigator.pop(ctx, true))),
              ]),
            ]),
          ),
        ),
      ),
    );
    if (apply == true) {
      setState(() {
        _who = who;
        _city = city;
        _feedVersion++;
      });
    }
  }

  Future<void> _upload() async {
    final state = context.readState;
    if (!state.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Log in to post reels')));
      Routes.openLogin(context);
      return;
    }
    if (state.myProfile == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Create your profile before posting reels'),
        action: SnackBarAction(label: 'Create', onPressed: () => Routes.openProfileForm(context)),
      ));
      return;
    }
    final path = await pickVideo(context);
    if (path == null || !mounted) return;
    final caption = await _askCaption();
    if (caption == null || !mounted) return;
    await state.uploadReel(filePath: path, caption: caption);
    if (!mounted) return;
    setState(() {
      _craftId = null;
      _who = PeopleFilter.all;
      _city = null;
      _feedVersion++;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your reel is live')));
  }

  Future<String?> _askCaption() {
    final ctrl = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(ctx).bottom + 16),
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Post reel', style: AppText.heading(20)),
            const SizedBox(height: 4),
            Text('Your reel will appear in the feed and on your profile.', style: AppText.ui(13, color: AppColors.inkMuted)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              autofocus: true,
              maxLines: 3,
              maxLength: 150,
              decoration: const InputDecoration(hintText: 'Write a caption (optional)'),
            ),
            const SizedBox(height: 8),
            GoldButton(label: 'Post reel', icon: Icons.send_rounded, onPressed: () => Navigator.pop(ctx, ctrl.text)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final top = MediaQuery.paddingOf(context).top;
    if (!state.isLoaded) return const ColoredBox(color: Colors.black);
    final reels = state.filteredReels(craftId: _craftId, who: _who, city: _city);
    final crafts = state.reelCraftIds;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(children: [
          Positioned.fill(
            child: reels.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.video_library_outlined, color: AppColors.onMediaMuted, size: 44),
                        const SizedBox(height: 12),
                        Text('No reels match these filters', style: AppText.heading(18, color: AppColors.onMedia)),
                        const SizedBox(height: 6),
                        Text('Try another craft or clear the filters.',
                            style: AppText.ui(13.5, color: AppColors.onMediaMuted)),
                        const SizedBox(height: 16),
                        GoldButton(
                          label: 'Clear filters',
                          expand: false,
                          pill: true,
                          height: 40,
                          onPressed: () => setState(() {
                            _craftId = null;
                            _who = PeopleFilter.all;
                            _city = null;
                          }),
                        ),
                      ]),
                    ),
                  )
                : ReelsFeed(
                    key: ValueKey('$_craftId|$_who|$_city|$_feedVersion'),
                    reels: reels,
                    topInset: top + 100,
                  ),
          ),
          // Header + filters
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Padding(
              padding: EdgeInsets.only(top: top + 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    Text('Reels', style: AppText.heading(24, weight: FontWeight.w800, color: AppColors.onMedia)),
                    const Spacer(),
                    Stack(clipBehavior: Clip.none, children: [
                      RoundIconButton(icon: Icons.tune_rounded, translucent: true, tooltip: 'Filters', onPressed: _openFilters),
                      if (_extraFilters > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 18,
                            height: 18,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(color: AppColors.brand, shape: BoxShape.circle),
                            child: Text('$_extraFilters', style: AppText.ui(10, weight: FontWeight.w800, color: AppColors.onBrand)),
                          ),
                        ),
                    ]),
                    const SizedBox(width: 8),
                    RoundIconButton(icon: Icons.add_rounded, translucent: true, active: true, tooltip: 'Post a reel', onPressed: _upload),
                  ]),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _CraftChip(label: 'All', selected: _craftId == null, onTap: () => setState(() => _craftId = null)),
                      for (final id in crafts)
                        _CraftChip(
                          label: state.categoryById(id).name,
                          selected: _craftId == id,
                          onTap: () => setState(() => _craftId = _craftId == id ? null : id),
                        ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _CraftChip extends StatelessWidget {
  const _CraftChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Pressable(
          onTap: onTap,
          borderRadius: 18,
          child: AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.ease,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.brand : AppColors.shade.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? AppColors.brand : AppColors.mediaBorder),
            ),
            child: Text(label,
                style: AppText.ui(13, weight: FontWeight.w700, color: selected ? AppColors.onBrand : AppColors.onMedia)),
          ),
        ),
      );
}

class _SheetChip extends StatelessWidget {
  const _SheetChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        borderRadius: 20,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.ink : AppColors.border, width: 1.2),
          ),
          child: Text(label, style: AppText.ui(13, weight: FontWeight.w600, color: selected ? Colors.white : AppColors.ink)),
        ),
      );
}

/// Full-screen player opened from a profile's reel grid.
class ReelViewerScreen extends StatelessWidget {
  const ReelViewerScreen({super.key, required this.professionalId, this.initialIndex = 0});
  final String professionalId;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    final reels = context.watchState.reelsBy(professionalId);
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(children: [
          Positioned.fill(
            child: reels.isEmpty
                ? const SizedBox()
                : ReelsFeed(reels: reels, initialIndex: initialIndex.clamp(0, reels.length - 1), topInset: top + 56),
          ),
          Positioned(
            top: top + 8,
            left: 12,
            child: RoundIconButton(icon: Icons.arrow_back, translucent: true, onPressed: () => Navigator.pop(context)),
          ),
        ]),
      ),
    );
  }
}

/// Grid of a professional's reels (used on profiles).
class ReelGrid extends StatelessWidget {
  const ReelGrid({super.key, required this.professionalId});
  final String professionalId;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final reels = state.reelsBy(professionalId);
    final pro = state.byId(professionalId);
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 9 / 14,
      ),
      itemCount: reels.length,
      itemBuilder: (_, i) => Pressable(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ReelViewerScreen(professionalId: professionalId, initialIndex: i),
        )),
        borderRadius: 10,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(fit: StackFit.expand, children: [
            CinemaImage(reels[i].poster.isNotEmpty ? reels[i].poster : (pro?.photo ?? ''), initials: pro?.initials, cacheWidth: 120),
            const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.imageScrim)),
            const Center(child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 34)),
            Positioned(
              left: 6,
              bottom: 6,
              child: Row(children: [
                const Icon(Icons.favorite_rounded, size: 12, color: Colors.white),
                const SizedBox(width: 3),
                Text('${state.likesFor(reels[i])}', style: AppText.ui(11, weight: FontWeight.w700, color: Colors.white)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
