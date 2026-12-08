import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/professional.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../account/account_screen.dart';
import '../shell/main_shell.dart';

/// "My Profile" tab — the signed-in user's dossier.
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final pro = state.myProfile;

    Widget body;
    if (!state.isLoggedIn) {
      body = _GuestPrompt();
    } else if (pro == null) {
      body = const _CreatePrompt();
    } else {
      body = _Dossier(pro: pro);
    }

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, kNavClearance),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Profile', style: AppText.heading(28, weight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            state.user == null ? 'Browsing as guest' : '${state.user!.name} · ${state.user!.email}',
            style: AppText.ui(13.5, color: AppColors.inkMuted),
          ),
          const SizedBox(height: 20),
          body,
          const SizedBox(height: 28),
          const AccountSections(),
        ]),
      ),
    );
  }
}

class _GuestPrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SurfaceCard(
        padding: const EdgeInsets.all(8),
        child: EmptyState(
          icon: Icons.badge_outlined,
          title: 'Showcase your craft',
          message: 'Sign in or register to create your professional profile and portfolio.',
          action: Column(children: [
            GoldButton(label: 'Register', onPressed: () => Routes.openRegister(context)),
            const SizedBox(height: 10),
            OutlineAction(label: 'Login', onPressed: () => Routes.openLogin(context)),
          ]),
        ),
      );
}

class _CreatePrompt extends StatelessWidget {
  const _CreatePrompt();

  @override
  Widget build(BuildContext context) {
    final user = context.watchState.user!;
    Widget step(int n, String t) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
              child: Text('$n', style: AppText.tech(11, color: AppColors.brandText)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(t, style: AppText.ui(14))),
          ]),
        );
    return Column(children: [
      SurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Hi ${user.firstName}, let’s build your dossier.', style: AppText.heading(20)),
          const SizedBox(height: 8),
          Text('Producers and casting teams discover talent through complete, verified profiles.',
              style: AppText.ui(14, color: AppColors.inkMuted)),
          const SizedBox(height: 20),
          step(1, 'Add your photo, craft and experience'),
          step(2, 'Tell your story, skills and languages'),
          step(3, 'Upload up to 10 portfolio photos'),
          const SizedBox(height: 8),
          GoldButton(
            label: 'Create Profile',
            icon: Icons.add,
            onPressed: () async {
              final saved = await Routes.openProfileForm(context);
              if (saved != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile submitted for review. Add portfolio photos next!')),
                );
              }
            },
          ),
        ]),
      ),
    ]);
  }
}

class _Dossier extends StatelessWidget {
  const _Dossier({required this.pro});
  final Professional pro;

  List<(String, bool)> get _checks => [
        ('Profile photo', pro.photo.isNotEmpty),
        ('About (40+ characters)', pro.about.trim().length >= 40),
        ('At least 3 skills', pro.skills.length >= 3),
        ('Languages', pro.languages.isNotEmpty),
        ('3+ portfolio photos', pro.portfolio.length >= 3),
        ('Contact details', pro.email.isNotEmpty && pro.phone.isNotEmpty),
      ];

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final craft = state.categoryById(pro.craftId);
    final checks = _checks;
    final done = checks.where((c) => c.$2).length;
    final pct = done / checks.length;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // ---- identity card
      Pressable(
        onTap: () => Routes.openProfile(context, pro.id),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 11,
            child: Stack(fit: StackFit.expand, children: [
              CinemaImage(pro.photo, initials: pro.initials, alignment: const Alignment(0, -0.4)),
              const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.imageScrim)),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
              ),
              Positioned(top: 12, left: 12, child: StatusPill(pro.status)),
              if (pro.isFeatured)
                const Positioned(top: 12, right: 12, child: VerifiedBadge(onMedia: true)),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(pro.name, style: AppText.heading(26, weight: FontWeight.w800, color: AppColors.onMedia)),
                  const SizedBox(height: 4),
                  Text(craft.singular, style: AppText.ui(14, weight: FontWeight.w600, color: AppColors.accent)),
                  const SizedBox(height: 6),
                  MonoLabel('${pro.city} · ${pro.experienceYears} yrs · ${pro.portfolio.length} photos', color: AppColors.onMedia),
                ]),
              ),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: OutlineAction(
            label: 'View public',
            icon: Icons.visibility_outlined,
            height: 48,
            onPressed: () => Routes.openProfile(context, pro.id),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GoldButton(
            label: 'Edit Profile',
            icon: Icons.edit_outlined,
            height: 48,
            onPressed: () async {
              final saved = await Routes.openProfileForm(context, edit: true);
              if (saved != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
              }
            },
          ),
        ),
      ]),
      const SizedBox(height: 20),
      // ---- completeness
      SurfaceCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('Profile strength', style: AppText.heading(16)),
            const Spacer(),
            Text('${(pct * 100).round()}%', style: AppText.tech(13, color: AppColors.brandText, weight: FontWeight.w700)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: pct),
              duration: const Duration(milliseconds: 700),
              curve: const Cubic(0.22, 1, 0.36, 1),
              builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 4, backgroundColor: AppColors.border),
            ),
          ),
          const SizedBox(height: 14),
          for (final c in checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Icon(c.$2 ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: 18, color: c.$2 ? AppColors.brand : AppColors.inkFaint),
                const SizedBox(width: 10),
                Text(c.$1, style: AppText.ui(13.5, color: c.$2 ? AppColors.ink : AppColors.inkMuted)),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 12),
      _ActionTile(
        icon: Icons.photo_library_outlined,
        title: 'My Portfolio',
        subtitle: '${pro.portfolio.length} of ${Professional.maxPortfolio} photos',
        onTap: () => Routes.openPortfolio(context, pro.id, editable: true),
      ),
      const SizedBox(height: 8),
      _ActionTile(
        icon: Icons.bookmarks_outlined,
        title: 'My Shortlist',
        subtitle: '${state.shortlist.length} saved professionals',
        onTap: () => Routes.openShortlist(context),
      ),
      const SizedBox(height: 8),
      _ActionTile(
        icon: Icons.tune,
        title: 'Profile visibility',
        subtitle: state.settings.profileVisible ? 'Visible in directory' : 'Hidden from directory',
        onTap: () => Routes.openSettings(context),
      ),
    ]);
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: SurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(icon, color: AppColors.brandText, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.ui(15, weight: FontWeight.w600)),
                Text(subtitle, style: AppText.ui(12.5, color: AppColors.inkMuted)),
              ]),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkFaint),
          ]),
        ),
      );
}
