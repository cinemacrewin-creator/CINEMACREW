import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/professional.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../reels/reels_screen.dart';
import 'portfolio_screen.dart';

class ArtistProfileScreen extends StatelessWidget {
  const ArtistProfileScreen({super.key, required this.professionalId});
  final String professionalId;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final pro = state.byId(professionalId);
    if (pro == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Profile unavailable',
          message: 'This profile may have been removed by an admin.',
        ),
      );
    }
    final craft = state.categoryById(pro.craftId);
    final mine = state.isMine(pro.id);
    final shortlisted = state.isShortlisted(pro.id);
    final heroH = MediaQuery.sizeOf(context).width * 1.15;

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          stretch: true,
          expandedHeight: heroH,
          backgroundColor: AppColors.shade,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: RoundIconButton(icon: Icons.arrow_back, translucent: true, tooltip: 'Back', onPressed: () => Navigator.maybePop(context)),
          ),
          actions: [
            RoundIconButton(
              icon: Icons.ios_share,
              translucent: true,
              tooltip: 'Share',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: 'https://cinemacrew.app/p/${pro.id} (demo link)'));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile link copied (demo)')));
              },
            ),
            const SizedBox(width: 8),
            if (!mine)
              RoundIconButton(
                icon: shortlisted ? Icons.bookmark : Icons.bookmark_border,
                active: shortlisted,
                translucent: true,
                tooltip: 'Shortlist',
                onPressed: () => state.toggleShortlist(pro.id),
              ),
            const SizedBox(width: 16),
          ],
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [StretchMode.zoomBackground],
            background: Stack(fit: StackFit.expand, children: [
              CinemaImage(pro.photo, initials: pro.initials, alignment: const Alignment(0, -0.3)),
              const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.imageScrim)),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment(0, -0.5),
                    colors: [Color(0x800A0A0C), Color(0x000A0A0C)],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 20,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (pro.isVerified) ...[const VerifiedBadge(onMedia: true), const SizedBox(height: 10)],
                  Text(pro.name, style: AppText.heading(34, weight: FontWeight.w800, height: 1.05, color: AppColors.onMedia)),
                  const SizedBox(height: 6),
                  Text(craft.singular, style: AppText.ui(16, weight: FontWeight.w600, color: AppColors.accent)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 14, runSpacing: 6, children: [
                    _Meta(icon: Icons.place_outlined, text: pro.city),
                    _Meta(icon: Icons.timelapse, text: '${pro.experienceYears} yrs experience'),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverList.list(children: [
            if (mine && pro.status != ProfileStatus.approved) ...[
              _StatusBanner(status: pro.status),
              const SizedBox(height: 16),
            ],
            _StatsRow(pro: pro),
            const SizedBox(height: 20),
            if (pro.showreel != null) ...[
              _ShowreelCard(pro: pro),
              const SizedBox(height: 28),
            ],
            if (state.reelsBy(pro.id).isNotEmpty) ...[
              _Heading('Reels · ${state.reelsBy(pro.id).length}'),
              ReelGrid(professionalId: pro.id),
              const SizedBox(height: 28),
            ],
            const _Heading('About'),
            _ExpandableText(pro.about.isEmpty ? pro.headline : pro.about),
            const SizedBox(height: 28),
            if (pro.skills.isNotEmpty) ...[
              const _Heading('Skills'),
              Wrap(spacing: 8, runSpacing: 8, children: [for (final s in pro.skills) Tag(s)]),
              const SizedBox(height: 28),
            ],
            if (pro.languages.isNotEmpty) ...[
              const _Heading('Languages'),
              Wrap(spacing: 8, runSpacing: 8, children: [for (final l in pro.languages) Tag(l, icon: Icons.translate)]),
              const SizedBox(height: 28),
            ],
            if (pro.gender != null || pro.playingAgeLabel != null || pro.heightCm != null) ...[
              const _Heading('Casting details'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                if (pro.gender != null) Tag(pro.gender!.label, icon: Icons.person_outline),
                if (pro.playingAgeLabel != null) Tag(pro.playingAgeLabel!, icon: Icons.cake_outlined),
                if (pro.heightCm != null) Tag('${pro.heightCm} cm', icon: Icons.height),
              ]),
              const SizedBox(height: 28),
            ],
            _Heading('Portfolio',
                trailing: pro.portfolio.isEmpty
                    ? null
                    : LinkText('View all ${pro.portfolio.length}',
                        color: AppColors.inkMuted, size: 13, onTap: () => Routes.openPortfolio(context, pro.id, editable: mine))),
            if (pro.portfolio.isEmpty)
              SurfaceCard(
                child: Row(children: [
                  const Icon(Icons.photo_library_outlined, color: AppColors.inkFaint),
                  const SizedBox(width: 12),
                  Expanded(child: Text('No portfolio photos yet.', style: AppText.ui(14, color: AppColors.inkMuted))),
                  if (mine) LinkText('Add', onTap: () => Routes.openPortfolio(context, pro.id, editable: true)),
                ]),
              )
            else
              _PortfolioPreview(pro: pro),
            const SizedBox(height: 28),
            if (pro.projects.isNotEmpty) ...[
              const _Heading('Featured projects'),
              SizedBox(
                height: 212,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: pro.projects.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _ProjectCard(project: pro.projects[i]),
                ),
              ),
              const SizedBox(height: 28),
            ],
            const _Heading('Contact'),
            _ContactCard(pro: pro, hidden: mine && !state.settings.showContactDetails),
            const SizedBox(height: 12),
            MonoLabel('Member since ${Fmt.ago(pro.joinedAt)} · ID ${pro.id.toUpperCase()}', color: AppColors.inkFaint),
            const SizedBox(height: 32),
          ]),
        ),
      ]),
      bottomNavigationBar: _ActionBar(pro: pro, mine: mine),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppColors.onMediaMuted),
        const SizedBox(width: 4),
        MonoLabel(text, color: AppColors.onMedia),
      ]);
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Expanded(child: Text(text, style: AppText.heading(19))),
          ?trailing,
        ]),
      );
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});
  final ProfileStatus status;
  @override
  Widget build(BuildContext context) {
    final pending = status == ProfileStatus.pending;
    final c = pending ? AppColors.warning : AppColors.danger;
    return SurfaceCard(
      borderColor: c.withValues(alpha: 0.5),
      child: Row(children: [
        Icon(pending ? Icons.hourglass_top_rounded : Icons.error_outline, color: c, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            pending
                ? 'Your profile is awaiting admin review and isn’t visible in the directory yet. '
                    '(Demo: log out and approve it via Admin login.)'
                : 'Your profile was not approved. Edit your details and save to resubmit.',
            style: AppText.ui(13, color: AppColors.ink),
          ),
        ),
      ]),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.pro});
  final Professional pro;
  @override
  Widget build(BuildContext context) {
    Widget cell(String v, String l) => Expanded(
          child: Column(children: [
            Text(v, style: AppText.heading(22)),
            const SizedBox(height: 4),
            MonoLabel(l, size: 9.5),
          ]),
        );
    Widget div() => Container(width: 1, height: 32, color: AppColors.border);
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(children: [
        cell('${pro.experienceYears}', 'Years'),
        div(),
        cell('${pro.projects.length}', 'Projects'),
        div(),
        cell('${pro.portfolio.length}', 'Portfolio'),
      ]),
    );
  }
}

class _ShowreelCard extends StatelessWidget {
  const _ShowreelCard({required this.pro});
  final Professional pro;
  @override
  Widget build(BuildContext context) {
    final r = pro.showreel!;
    return Pressable(
      onTap: () => Routes.openReel(context, pro.id, fromProfile: true),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(fit: StackFit.expand, children: [
            CinemaImage(r.poster),
            const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.imageScrim)),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
            ),
            Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.brandGradient,
                  boxShadow: [BoxShadow(color: AppColors.brand.withValues(alpha: 0.35), blurRadius: 24)],
                ),
                child: const Icon(Icons.play_arrow_rounded, color: AppColors.shade, size: 34),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: MonoLabel('Screening room', color: AppColors.onMediaMuted),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Row(children: [
                Expanded(child: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.heading(15, color: AppColors.onMedia))),
                MonoLabel('${r.resolution} • ${r.fps}FPS • ${Fmt.duration(r.durationSeconds)}', color: AppColors.onMedia),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ExpandableText extends StatefulWidget {
  const _ExpandableText(this.text);
  final String text;
  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    final style = AppText.ui(14.5, color: AppColors.inkMuted, height: 1.6);
    final long = widget.text.length > 180;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AnimatedSize(
        duration: Motion.medium,
        curve: Motion.ease,
        alignment: Alignment.topCenter,
        child: Text(widget.text, style: style, maxLines: _open || !long ? null : 4, overflow: _open ? null : TextOverflow.fade),
      ),
      if (long) LinkText(_open ? 'Show less' : 'Read more', size: 13, onTap: () => setState(() => _open = !_open)),
    ]);
  }
}

class _PortfolioPreview extends StatelessWidget {
  const _PortfolioPreview({required this.pro});
  final Professional pro;
  @override
  Widget build(BuildContext context) {
    final items = pro.portfolio.take(6).toList();
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 6, crossAxisSpacing: 6),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final more = i == 5 && pro.portfolio.length > 6;
        return Pressable(
          onTap: () => more
              ? Routes.openPortfolio(context, pro.id)
              : openPhotoViewer(context, pro.portfolio, i, title: pro.name),
          borderRadius: 8,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(fit: StackFit.expand, children: [
              CinemaImage(items[i], cacheWidth: 130),
              if (more)
                Container(
                  color: AppColors.shade.withValues(alpha: 0.7),
                  alignment: Alignment.center,
                  child: Text('+${pro.portfolio.length - 5}', style: AppText.heading(20)),
                ),
            ]),
          ),
        );
      },
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});
  final FeaturedProject project;
  @override
  Widget build(BuildContext context) => Container(
        width: 220,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 110,
            width: double.infinity,
            child: Stack(fit: StackFit.expand, children: [
              CinemaImage(project.image, cacheWidth: 220),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.shade.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: MonoLabel('${project.year}', color: AppColors.onMedia, size: 9.5),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(project.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.heading(15)),
              const SizedBox(height: 4),
              Text(project.role, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, color: AppColors.inkMuted)),
              const SizedBox(height: 8),
              MonoLabel(project.format, color: AppColors.brandText, size: 9.5),
            ]),
          ),
        ]),
      );
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.pro, required this.hidden});
  final Professional pro;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    if (hidden) {
      return SurfaceCard(
        child: Text('Contact details are hidden. Turn on “Show contact details” in Settings.',
            style: AppText.ui(13.5, color: AppColors.inkMuted)),
      );
    }
    Widget row(IconData icon, String label, String value) => Pressable(
          onTap: () {
            Clipboard.setData(ClipboardData(text: value));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label copied')));
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Icon(icon, size: 18, color: AppColors.brandText),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  MonoLabel(label, size: 9.5),
                  const SizedBox(height: 2),
                  Text(value, style: AppText.ui(14.5, weight: FontWeight.w500)),
                ]),
              ),
              const Icon(Icons.copy_rounded, size: 16, color: AppColors.inkFaint),
            ]),
          ),
        );
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(children: [
        row(Icons.alternate_email, 'Email', pro.email),
        const Divider(),
        row(Icons.phone_outlined, 'Phone', pro.phone),
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            const Icon(Icons.info_outline, size: 14, color: AppColors.inkFaint),
            const SizedBox(width: 8),
            Expanded(child: Text('Dummy contact details for demo purposes only.', style: AppText.ui(12, color: AppColors.inkFaint))),
          ]),
        ),
      ]),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.pro, required this.mine});
  final Professional pro;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: mine
          ? Row(children: [
              Expanded(
                child: OutlineAction(
                  label: 'Portfolio',
                  icon: Icons.photo_library_outlined,
                  height: 50,
                  onPressed: () => Routes.openPortfolio(context, pro.id, editable: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GoldButton(
                  label: 'Edit Profile',
                  icon: Icons.edit_outlined,
                  height: 50,
                  onPressed: () => Routes.openProfileForm(context, edit: true),
                ),
              ),
            ])
          : Row(children: [
              Expanded(
                child: OutlineAction(
                  label: state.isShortlisted(pro.id) ? 'Shortlisted' : 'Shortlist',
                  icon: state.isShortlisted(pro.id) ? Icons.bookmark : Icons.bookmark_border,
                  height: 50,
                  color: state.isShortlisted(pro.id) ? AppColors.brand : AppColors.ink,
                  onPressed: () => state.toggleShortlist(pro.id),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GoldButton(
                  label: 'Contact',
                  icon: Icons.mail_outline,
                  height: 50,
                  onPressed: () => _showContactSheet(context, pro),
                ),
              ),
            ]),
    );
  }

  void _showContactSheet(BuildContext context, Professional pro) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Contact ${pro.name.split(' ').first}', style: AppText.heading(20)),
            const SizedBox(height: 6),
            Text('In-app chat isn’t part of this demo. Use the dummy details below.',
                style: AppText.ui(13.5, color: AppColors.inkMuted)),
            const SizedBox(height: 16),
            _ContactCard(pro: pro, hidden: false),
          ]),
        ),
      ),
    );
  }
}
