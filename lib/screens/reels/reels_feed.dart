import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../core/format.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/reel.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';

/// Shared mute state across the whole feed (like Instagram/YouTube Shorts).
final ValueNotifier<bool> reelsMuted = ValueNotifier(false);

/// Full-screen vertical feed of reels. Only the page on screen plays; it
/// pauses automatically when its tab or route is hidden (TickerMode).
class ReelsFeed extends StatefulWidget {
  const ReelsFeed({super.key, required this.reels, this.initialIndex = 0, this.topInset = 0});
  final List<Reel> reels;
  final int initialIndex;

  /// Space reserved at the top for overlaid chrome (filters, back button).
  final double topInset;

  @override
  State<ReelsFeed> createState() => _ReelsFeedState();
}

class _ReelsFeedState extends State<ReelsFeed> {
  late final _page = PageController(initialPage: widget.initialIndex);
  late int _current = widget.initialIndex;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
        controller: _page,
        scrollDirection: Axis.vertical,
        itemCount: widget.reels.length,
        onPageChanged: (i) => setState(() => _current = i),
        itemBuilder: (_, i) => _ReelPage(
          key: ValueKey(widget.reels[i].id),
          reel: widget.reels[i],
          active: i == _current,
          topInset: widget.topInset,
        ),
      );
}

class _ReelPage extends StatefulWidget {
  const _ReelPage({super.key, required this.reel, required this.active, required this.topInset});
  final Reel reel;
  final bool active;
  final double topInset;

  @override
  State<_ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<_ReelPage> {
  VideoPlayerController? _c;
  bool _failed = false;
  bool _userPaused = false;
  bool _visible = true;
  bool _heartBurst = false;

  @override
  void initState() {
    super.initState();
    _init();
    reelsMuted.addListener(_applyMute);
  }

  Future<void> _init() async {
    final r = widget.reel;
    final c = r.isNetwork
        ? VideoPlayerController.networkUrl(Uri.parse(r.source), videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true))
        : VideoPlayerController.file(File(r.source));
    setState(() {
      _c = c;
      _failed = false;
    });
    try {
      await c.initialize();
      await c.setLooping(true);
      _applyMute();
      if (!mounted) return;
      c.addListener(_tick);
      _sync();
      setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  void _applyMute() => _c?.setVolume(reelsMuted.value ? 0 : 1);

  /// Play only when this page is current, its tab/route is visible and the
  /// user hasn't paused it.
  void _sync() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return;
    final shouldPlay = widget.active && _visible && !_userPaused;
    if (shouldPlay && !c.value.isPlaying) c.play();
    if (!shouldPlay && c.value.isPlaying) c.pause();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.of(context);
    _sync();
  }

  @override
  void didUpdateWidget(_ReelPage old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) {
      if (!widget.active) {
        _userPaused = false;
        _c?.seekTo(Duration.zero);
      }
      _sync();
    }
  }

  @override
  void dispose() {
    reelsMuted.removeListener(_applyMute);
    _c?.removeListener(_tick);
    _c?.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() => _userPaused = !_userPaused);
    _sync();
  }

  void _like({bool fromDoubleTap = false}) {
    final state = context.readState;
    if (fromDoubleTap) {
      setState(() => _heartBurst = true);
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _heartBurst = false);
      });
      if (state.isLiked(widget.reel.id)) return;
    }
    HapticFeedback.lightImpact();
    state.toggleLike(widget.reel.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final r = widget.reel;
    final pro = state.byId(r.professionalId);
    final c = _c;
    final ready = c != null && c.value.isInitialized;
    final liked = state.isLiked(r.id);
    final mine = state.isMine(r.professionalId);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _togglePause,
      onDoubleTap: () => _like(fromDoubleTap: true),
      child: ColoredBox(
        color: Colors.black,
        child: Stack(fit: StackFit.expand, children: [
          // Poster while loading / on error.
          if (!ready)
            Opacity(
              opacity: 0.55,
              child: CinemaImage(r.poster.isNotEmpty ? r.poster : (pro?.photo ?? ''), initials: pro?.initials),
            ),
          if (ready)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(width: c.value.size.width, height: c.value.size.height, child: VideoPlayer(c)),
            ),
          if (!ready && !_failed) const Center(child: CircularProgressIndicator(color: AppColors.brand)),
          if (_failed)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.wifi_off_rounded, color: AppColors.onMedia, size: 36),
                  const SizedBox(height: 12),
                  Text(r.isNetwork ? 'Couldn’t load this reel.\nSample reels need an internet connection.' : 'Couldn’t play this video.',
                      textAlign: TextAlign.center, style: AppText.ui(14, color: AppColors.onMedia)),
                  const SizedBox(height: 16),
                  GoldButton(label: 'Retry', expand: false, pill: true, height: 38, onPressed: () {
                    _c?.dispose();
                    _init();
                  }),
                ]),
              ),
            ),
          // Paused indicator
          if (ready && _userPaused)
            const Center(child: Icon(Icons.play_arrow_rounded, size: 84, color: Color(0xCCFFFFFF))),
          // Double-tap heart
          Center(
            child: AnimatedScale(
              scale: _heartBurst ? 1 : 0,
              duration: Motion.medium,
              curve: Curves.elasticOut,
              child: const Icon(Icons.favorite_rounded, size: 110, color: Colors.white),
            ),
          ),
          // Readability scrims
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x990A0A0C), Color(0x000A0A0C), Color(0x000A0A0C), Color(0xCC0A0A0C)],
                  stops: [0, 0.22, 0.55, 1],
                ),
              ),
            ),
          ),
          // Right action rail
          Positioned(
            right: 12,
            bottom: bottom + 96,
            child: Column(children: [
              _RailButton(
                icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: liked ? AppColors.danger : AppColors.onMedia,
                label: _compact(state.likesFor(r)),
                onTap: _like,
              ),
              if (pro != null && !mine)
                _RailButton(
                  icon: state.isShortlisted(pro.id) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: state.isShortlisted(pro.id) ? AppColors.brand : AppColors.onMedia,
                  label: 'Shortlist',
                  onTap: () => state.toggleShortlist(pro.id),
                ),
              ValueListenableBuilder(
                valueListenable: reelsMuted,
                builder: (_, muted, _) => _RailButton(
                  icon: muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  label: muted ? 'Muted' : 'Sound',
                  onTap: () => reelsMuted.value = !muted,
                ),
              ),
              if (mine)
                _RailButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete',
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete this reel?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) state.deleteReel(r.id);
                  },
                ),
            ]),
          ),
          // Bottom info
          Positioned(
            left: 16,
            right: 84,
            bottom: bottom + 28,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (pro != null)
                Pressable(
                  onTap: () => Routes.openProfile(context, pro.id),
                  child: Row(children: [
                    Avatar(path: pro.photo, initials: pro.initials, size: 40, gold: pro.isVerified),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Flexible(
                            child: Text(pro.name,
                                overflow: TextOverflow.ellipsis, style: AppText.ui(15, weight: FontWeight.w700, color: AppColors.onMedia)),
                          ),
                          if (pro.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified_rounded, size: 15, color: AppColors.brand),
                          ],
                        ]),
                        Text('${state.categoryById(pro.craftId).singular} · ${pro.city}',
                            style: AppText.ui(12.5, color: AppColors.onMediaMuted)),
                      ]),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.onMedia),
                      ),
                      child: Text('Profile', style: AppText.ui(12, weight: FontWeight.w700, color: AppColors.onMedia)),
                    ),
                  ]),
                ),
              if (r.caption.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(r.caption, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppText.ui(14, color: AppColors.onMedia)),
              ],
              const SizedBox(height: 6),
              MonoLabel('${_compact(r.views)} views · ${Fmt.ago(r.postedAt)}', color: AppColors.onMediaMuted, size: 10),
            ]),
          ),
          // Progress bar
          if (ready)
            Positioned(
              left: 0,
              right: 0,
              bottom: bottom + 8,
              child: SizedBox(
                height: 3,
                child: VideoProgressIndicator(
                  c,
                  allowScrubbing: true,
                  padding: EdgeInsets.zero,
                  colors: const VideoProgressColors(
                    playedColor: AppColors.brand,
                    bufferedColor: Color(0x55FFFFFF),
                    backgroundColor: Color(0x22FFFFFF),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  static String _compact(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1)}K' : '$n';
}

class _RailButton extends StatelessWidget {
  const _RailButton({required this.icon, required this.label, required this.onTap, this.color = AppColors.onMedia});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Pressable(
          onTap: onTap,
          scale: 0.88,
          borderRadius: 24,
          child: Column(children: [
            Icon(icon, size: 30, color: color, shadows: const [Shadow(color: Color(0x66000000), blurRadius: 8)]),
            const SizedBox(height: 3),
            Text(label, style: AppText.ui(11.5, weight: FontWeight.w600, color: AppColors.onMedia)),
          ]),
        ),
      );
}
