import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/mock/sample_media.dart';
import '../../data/models/professional.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../services/media_service.dart';

/// Portfolio gallery (max 10 photos) with add / remove for the owner.
class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key, required this.professionalId, this.editable = false});
  final String professionalId;
  final bool editable;

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  bool _editing = false;

  Future<void> _add(Professional pro) async {
    final room = Professional.maxPortfolio - pro.portfolio.length;
    if (room <= 0) {
      _toast('Portfolio is full — remove a photo to add another (10 max).');
      return;
    }
    final picked = await pickPhotos(
      context,
      title: 'Add to portfolio ($room left)',
      max: room,
      sampleLibrary: SampleMedia.portfolioLibrary,
      exclude: pro.portfolio,
    );
    if (picked == null || picked.isEmpty || !mounted) return;
    await context.readState.addPortfolioPhotos(pro.id, picked);
    _toast('${picked.length} photo${picked.length == 1 ? '' : 's'} added');
  }

  Future<void> _remove(Professional pro, int index) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove photo?'),
        content: const Text('This photo will be removed from your portfolio.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.readState.removePortfolioPhoto(pro.id, index);
      _toast('Photo removed');
    }
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final pro = state.byId(widget.professionalId);
    if (pro == null) return Scaffold(appBar: AppBar());
    final canEdit = widget.editable || state.isMine(pro.id);
    final count = pro.portfolio.length;
    final full = count >= Professional.maxPortfolio;

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(canEdit ? 'My Portfolio' : 'Portfolio'),
          MonoLabel(pro.name, size: 9.5),
        ]),
        actions: [
          if (canEdit && count > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: LinkText(_editing ? 'Done' : 'Edit', onTap: () => setState(() => _editing = !_editing)),
            ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(children: [
            Row(children: [
              MonoLabel('$count / ${Professional.maxPortfolio} photos', color: full ? AppColors.brand : AppColors.inkMuted),
              const Spacer(),
              if (canEdit) MonoLabel(full ? 'Limit reached' : '${Professional.maxPortfolio - count} slots left'),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: count / Professional.maxPortfolio),
                duration: Motion.slow,
                curve: Motion.ease,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 3,
                  backgroundColor: AppColors.border,
                  color: AppColors.brand,
                ),
              ),
            ),
          ]),
        ),
        Expanded(
          child: count == 0
              ? Center(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.photo_library_outlined,
                      title: 'No photos yet',
                      message: canEdit
                          ? 'Showcase your best work. Add up to 10 stills, behind-the-scenes or production photos.'
                          : '${pro.name.split(' ').first} hasn’t added portfolio photos yet.',
                      action: canEdit
                          ? GoldButton(label: 'Add photos', icon: Icons.add_photo_alternate_outlined, expand: false, onPressed: () => _add(pro))
                          : null,
                    ),
                  ),
                )
              : GridView.builder(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 120 + MediaQuery.paddingOf(context).bottom),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 4 / 5,
                  ),
                  itemCount: count,
                  itemBuilder: (_, i) => _Tile(
                    path: pro.portfolio[i],
                    index: i,
                    editing: _editing,
                    onOpen: () => openPhotoViewer(
                      context,
                      pro.portfolio,
                      i,
                      title: pro.name,
                      onDelete: canEdit ? (idx) => _remove(pro, idx) : null,
                    ),
                    onRemove: () => _remove(pro, i),
                    onLongPress: canEdit ? () => setState(() => _editing = true) : null,
                  ),
                ),
        ),
      ]),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: canEdit && count > 0
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GoldButton(
                label: full ? 'Portfolio full (10/10)' : 'Add photos',
                icon: Icons.add_photo_alternate_outlined,
                onPressed: full ? null : () => _add(pro),
              ),
            )
          : null,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.path,
    required this.index,
    required this.editing,
    required this.onOpen,
    required this.onRemove,
    this.onLongPress,
  });
  final String path;
  final int index;
  final bool editing;
  final VoidCallback onOpen;
  final VoidCallback onRemove;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: editing ? onRemove : onOpen,
        onLongPress: onLongPress,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(fit: StackFit.expand, children: [
            CinemaImage(path, cacheWidth: 200),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
            ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.shade.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: MonoLabel('Frame ${(index + 1).toString().padLeft(2, '0')}', color: AppColors.onMedia, size: 9),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: AnimatedScale(
                scale: editing ? 1 : 0,
                duration: Motion.medium,
                curve: Motion.ease,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.shade.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.danger),
                  ),
                  child: const Icon(Icons.close, size: 16, color: AppColors.danger),
                ),
              ),
            ),
          ]),
        ),
      );
}

/// Full-screen swipeable viewer with pinch-zoom.
void openPhotoViewer(BuildContext context, List<String> photos, int initial, {String? title, void Function(int)? onDelete}) {
  Navigator.of(context).push(PageRouteBuilder(
    opaque: false,
    barrierColor: AppColors.shade,
    transitionDuration: Motion.medium,
    reverseTransitionDuration: Motion.fast,
    pageBuilder: (_, _, _) => _PhotoViewer(photos: photos, initial: initial, title: title, onDelete: onDelete),
    transitionsBuilder: (_, a, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: a, curve: Motion.ease),
      child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(CurvedAnimation(parent: a, curve: Motion.ease)), child: child),
    ),
  ));
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photos, required this.initial, this.title, this.onDelete});
  final List<String> photos;
  final int initial;
  final String? title;
  final void Function(int)? onDelete;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _page = PageController(initialPage: widget.initial);
  late int _i = widget.initial;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.shade,
        body: Stack(children: [
          PageView.builder(
            controller: _page,
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _i = i),
            itemBuilder: (_, i) => InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(child: CinemaImage(widget.photos[i], fit: BoxFit.contain)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                RoundIconButton(icon: Icons.close, translucent: true, onPressed: () => Navigator.pop(context)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (widget.title != null) Text(widget.title!, style: AppText.heading(15, color: AppColors.onMedia)),
                    MonoLabel('Frame ${_i + 1} of ${widget.photos.length}', color: AppColors.onMediaMuted),
                  ]),
                ),
                if (widget.onDelete != null)
                  RoundIconButton(
                    icon: Icons.delete_outline,
                    translucent: true,
                    tooltip: 'Remove',
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onDelete!(_i);
                    },
                  ),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 24,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var k = 0; k < widget.photos.length; k++)
                AnimatedContainer(
                  duration: Motion.medium,
                  curve: Motion.ease,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: k == _i ? 18 : 6,
                  height: 3,
                  decoration: BoxDecoration(
                    color: k == _i ? AppColors.brand : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ]),
          ),
        ]),
      );
}
