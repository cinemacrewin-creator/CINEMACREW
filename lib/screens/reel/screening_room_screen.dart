import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/professional.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../profile/artist_profile_screen.dart';

/// Distraction-free showreel player. Playback is simulated over the reel's
/// poster frame (no video files are bundled with the demo).
class ScreeningRoomScreen extends StatefulWidget {
  const ScreeningRoomScreen({super.key, required this.professionalId, this.fromProfile = false});
  final String professionalId;
  final bool fromProfile;

  @override
  State<ScreeningRoomScreen> createState() => _ScreeningRoomScreenState();
}

class _ScreeningRoomScreenState extends State<ScreeningRoomScreen> with SingleTickerProviderStateMixin {
  AnimationController? _clock;
  bool _controls = true;
  bool _muted = false;
  bool _scrubbing = false;

  Showreel? get _reel => context.readState.byId(widget.professionalId)?.showreel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_clock != null) return;
    final reel = _reel;
    if (reel == null) return;
    _clock = AnimationController(vsync: this, duration: Duration(seconds: reel.durationSeconds))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) setState(() => _controls = true);
      });
    if (context.readState.settings.autoplayReels) _clock!.forward();
  }

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  bool get _playing => _clock?.isAnimating ?? false;

  void _toggle() {
    final c = _clock!;
    setState(() {
      if (c.isAnimating) {
        c.stop();
      } else {
        if (c.isCompleted) c.value = 0;
        c.forward();
      }
    });
  }

  void _seek(double seconds) {
    final c = _clock!;
    final total = c.duration!.inMilliseconds / 1000;
    final wasPlaying = c.isAnimating;
    c.value = (seconds / total).clamp(0, 1);
    if (wasPlaying) c.forward();
    setState(() {});
  }

  double get _seconds => (_clock?.value ?? 0) * (_reel?.durationSeconds ?? 0);

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final pro = state.byId(widget.professionalId);
    final reel = pro?.showreel;
    if (pro == null || reel == null || _clock == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.videocam_off_outlined, title: 'No showreel', message: 'This profile has no showreel yet.'),
      );
    }
    final ratio = reel.aspect == '16:9' ? 16 / 9 : 2.39;
    final marks = state.bookmarksFor(pro.id);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: AppColors.onMedia,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: const IconThemeData(color: AppColors.onMedia),
        leading: IconButton(icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30), onPressed: () => Navigator.pop(context)),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const MonoLabel('Screening room', color: AppColors.brand, size: 9.5),
          Text(reel.title, style: AppText.heading(16, color: AppColors.onMedia)),
        ]),
      ),
      body: ListView(padding: EdgeInsets.zero, children: [
        const SizedBox(height: 24),
        // ---- player
        GestureDetector(
          onTap: () => setState(() => _controls = !_controls),
          onDoubleTapDown: (d) {
            final w = MediaQuery.sizeOf(context).width;
            _seek(_seconds + (d.localPosition.dx > w / 2 ? 10 : -10));
          },
          child: AspectRatio(
            aspectRatio: ratio,
            child: AnimatedBuilder(
              animation: _clock!,
              builder: (_, _) => Stack(fit: StackFit.expand, children: [
                ClipRect(
                  child: Transform.scale(
                    scale: 1.0 + 0.12 * _clock!.value,
                    alignment: Alignment(-0.6 + 1.2 * _clock!.value, 0),
                    child: CinemaImage(reel.poster),
                  ),
                ),
                // Subtle grade / vignette
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(radius: 1.1, colors: [Colors.transparent, Color(0xAA000000)]),
                  ),
                ),
                AnimatedOpacity(
                  opacity: _controls || !_playing ? 1 : 0,
                  duration: Motion.medium,
                  curve: Motion.ease,
                  child: Stack(fit: StackFit.expand, children: [
                    const ColoredBox(color: Color(0x33000000)),
                    Positioned(
                      top: 10,
                      left: 12,
                      child: MonoLabel('${reel.resolution} • ${reel.fps}FPS • ${reel.aspect}', color: AppColors.onMedia, size: 9.5),
                    ),
                    Positioned(
                      top: 10,
                      right: 12,
                      child: Row(children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _playing ? AppColors.danger : AppColors.onMediaMuted,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        MonoLabel(Fmt.timecode(_seconds, fps: reel.fps), color: AppColors.onMedia, size: 9.5),
                      ]),
                    ),
                    Center(
                      child: Pressable(
                        onTap: _toggle,
                        borderRadius: 40,
                        scale: 0.92,
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.45),
                            border: Border.all(color: AppColors.onMedia.withValues(alpha: 0.5)),
                          ),
                          child: Icon(
                            _playing ? Icons.pause_rounded : (_clock!.isCompleted ? Icons.replay_rounded : Icons.play_arrow_rounded),
                            color: AppColors.onMedia,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
        ),
        // ---- scrubber
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: AnimatedBuilder(
            animation: _clock!,
            builder: (_, _) => Column(children: [
              _Scrubber(
                value: _clock!.value,
                marks: [for (final m in marks) m / reel.durationSeconds],
                active: _scrubbing,
                onStart: () => setState(() => _scrubbing = true),
                onEnd: () => setState(() => _scrubbing = false),
                onChanged: (v) => _seek(v * reel.durationSeconds),
              ),
              const SizedBox(height: 8),
              Row(children: [
                MonoLabel(Fmt.timecode(_seconds, fps: reel.fps), color: AppColors.onMedia),
                const Spacer(),
                MonoLabel(Fmt.timecode(reel.durationSeconds.toDouble(), fps: reel.fps)),
              ]),
            ]),
          ),
        ),
        // ---- transport
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            RoundIconButton(translucent: true, icon: _muted ? Icons.volume_off_outlined : Icons.volume_up_outlined, tooltip: 'Mute', onPressed: () => setState(() => _muted = !_muted)),
            RoundIconButton(translucent: true, icon: Icons.replay_10_rounded, size: 46, tooltip: 'Back 10s', onPressed: () => _seek(_seconds - 10)),
            Pressable(
              onTap: _toggle,
              borderRadius: 40,
              scale: 0.94,
              child: Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.brandGradient),
                child: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: AppColors.shade, size: 34),
              ),
            ),
            RoundIconButton(translucent: true, icon: Icons.forward_10_rounded, size: 46, tooltip: 'Forward 10s', onPressed: () => _seek(_seconds + 10)),
            RoundIconButton(
              translucent: true,
              icon: Icons.bookmark_add_outlined,
              tooltip: 'Bookmark timestamp',
              active: marks.isNotEmpty,
              onPressed: () {
                HapticFeedback.mediumImpact();
                state.addBookmark(pro.id, _seconds.floor());
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                    content: Text('Bookmarked ${Fmt.timecode(_seconds.floorToDouble(), fps: reel.fps)}'),
                    duration: const Duration(milliseconds: 1200),
                  ));
              },
            ),
          ]),
        ),
        // ---- bookmarks
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('Casting bookmarks', style: AppText.heading(17, color: AppColors.onMedia)),
              const Spacer(),
              MonoLabel('${marks.length} marked', color: AppColors.onMediaMuted),
            ]),
            const SizedBox(height: 12),
            if (marks.isEmpty)
              SurfaceCard(
                color: const Color(0xFF141418),
                borderColor: AppColors.mediaBorder,
                child: Text('Tap the bookmark button to mark standout moments for your casting notes.',
                    style: AppText.ui(13.5, color: AppColors.onMediaMuted)),
              )
            else
              ...marks.map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Pressable(
                      onTap: () => _seek(m.toDouble()),
                      child: SurfaceCard(
                        color: const Color(0xFF141418),
                        borderColor: AppColors.mediaBorder,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(children: [
                          const Icon(Icons.bookmark, size: 16, color: AppColors.brand),
                          const SizedBox(width: 10),
                          MonoLabel(Fmt.timecode(m.toDouble(), fps: reel.fps), color: AppColors.onMedia, size: 12),
                          const Spacer(),
                          MonoLabel('Jump', color: AppColors.brand),
                          IconButton(
                            icon: const Icon(Icons.close, size: 16, color: AppColors.onMediaMuted),
                            onPressed: () => state.removeBookmark(pro.id, m),
                          ),
                        ]),
                      ),
                    ),
                  )),
            const SizedBox(height: 24),
            Text('Artist', style: AppText.heading(17, color: AppColors.onMedia)),
            const SizedBox(height: 12),
            Pressable(
              // Opened from the profile → just go back; otherwise swap the
              // player for the profile so the back stack stays clean.
              onTap: () => widget.fromProfile
                  ? Navigator.pop(context)
                  : Navigator.of(context).pushReplacement(
                      CinemaPageRoute(
                        builder: (_) => ArtistProfileScreen(professionalId: pro.id),
                        settings: RouteSettings(name: '/profile/${pro.id}'),
                      ),
                    ),
              child: SurfaceCard(
                color: const Color(0xFF141418),
                borderColor: AppColors.mediaBorder,
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Avatar(path: pro.photo, initials: pro.initials, size: 48, gold: pro.isVerified),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(pro.name, style: AppText.ui(15, weight: FontWeight.w600, color: AppColors.onMedia)),
                      Text('${state.categoryById(pro.craftId).singular} · ${pro.city}',
                          style: AppText.ui(12.5, color: AppColors.onMediaMuted)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.onMediaMuted),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.onMediaMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text('Demo: video playback is simulated over the reel’s poster frame',
                    style: AppText.ui(12, color: AppColors.onMediaMuted)),
              ),
            ]),
            SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
          ]),
        ),
      ]),
    );
  }
}

class _Scrubber extends StatelessWidget {
  const _Scrubber({
    required this.value,
    required this.marks,
    required this.onChanged,
    required this.onStart,
    required this.onEnd,
    required this.active,
  });
  final double value;
  final List<double> marks;
  final ValueChanged<double> onChanged;
  final VoidCallback onStart;
  final VoidCallback onEnd;
  final bool active;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        final w = c.maxWidth;
        void at(double dx) => onChanged((dx / w).clamp(0, 1));
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => at(d.localPosition.dx),
          onHorizontalDragStart: (d) {
            onStart();
            at(d.localPosition.dx);
          },
          onHorizontalDragUpdate: (d) => at(d.localPosition.dx),
          onHorizontalDragEnd: (_) => onEnd(),
          child: SizedBox(
            height: 28,
            child: Stack(alignment: Alignment.centerLeft, clipBehavior: Clip.none, children: [
              Container(height: 3, decoration: BoxDecoration(color: AppColors.mediaBorder, borderRadius: BorderRadius.circular(2))),
              Container(
                height: 3,
                width: w * value,
                decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(2)),
              ),
              for (final m in marks)
                Positioned(
                  left: w * m - 1,
                  child: Container(width: 2, height: 11, color: AppColors.onMedia),
                ),
              Positioned(
                left: w * value - (active ? 8 : 6),
                child: AnimatedContainer(
                  duration: Motion.fast,
                  width: active ? 16 : 12,
                  height: active ? 16 : 12,
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: AppColors.brand.withValues(alpha: 0.5), blurRadius: active ? 12 : 6)],
                  ),
                ),
              ),
            ]),
          ),
        );
      });
}
