import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/repositories/mock/mock_repositories.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../reels/reels_screen.dart';

/// My Account tab.
/// Account, settings and activity sections — shown inside the Profile tab.
class AccountSections extends StatelessWidget {
  const AccountSections({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Demo changes made in this session stay in memory until the app is closed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.readState.logout();
      if (context.mounted) Routes.goWelcome(context);
    }
  }

  void _showDemoGuide(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          builder: (_, scroll) => ListView(controller: scroll, padding: const EdgeInsets.fromLTRB(16, 0, 16, 32), children: [
            Text('Demo guide', style: AppText.heading(22)),
            const SizedBox(height: 16),
            for (final (t, b) in const [
              ('Demo login', '${MockAuthRepository.demoEmail} / ${MockAuthRepository.demoPassword}\nor tap “Continue as Demo User”.'),
              ('Admin', 'Welcome → Admin login · admin@cinemacrew.app / admin1234'),
              ('Flow 1 · Discover', 'Home → Explore → pick a craft → listing → profile → portfolio.'),
              ('Flow 2 · Your profile', 'Register → My Profile → Create Profile → add portfolio photos.'),
              ('Flow 3 · Admin', 'Admin login → approve/reject profiles and casting calls → feature profiles.'),
              ('Reels', 'Reels tab → filter by craft, Male / Female / Children or city → + to post a video from your phone.'),
              ('Data', 'Everything is fictional and stored in memory. Restarting the app resets the demo.'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SurfaceCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    MonoLabel(t, color: AppColors.brandText),
                    const SizedBox(height: 6),
                    Text(b, style: AppText.ui(14)),
                  ]),
                ),
              ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final user = state.user;
    final pro = state.myProfile;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Group(title: 'Profile', items: [
          _Item(Icons.edit_outlined, pro == null ? 'Create Profile' : 'Edit Profile',
              enabled: user != null,
              onTap: () => Routes.openProfileForm(context, edit: pro != null)),
          _Item(Icons.photo_library_outlined, 'My Portfolio',
              value: pro == null ? null : '${pro.portfolio.length}/10',
              enabled: pro != null,
              onTap: () => Routes.openPortfolio(context, pro!.id, editable: true)),
          _Item(Icons.slow_motion_video_rounded, 'My Reels',
              value: pro == null ? null : '${state.reelsBy(pro.id).length}',
              enabled: pro != null && state.reelsBy(pro.id).isNotEmpty,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ReelViewerScreen(professionalId: pro!.id),
                  ))),
          _Item(Icons.bookmarks_outlined, 'Shortlist', value: '${state.shortlist.length}', onTap: () => Routes.openShortlist(context)),
        ]),
        const SizedBox(height: 16),
        _Group(title: 'Events & auditions', items: [
          _Item(Icons.assignment_turned_in_outlined, 'My applications',
              value: '${state.myApplications.length}',
              enabled: pro != null,
              onTap: () => Routes.openMyApplications(context)),
          _Item(Icons.campaign_outlined, 'My casting calls',
              value: '${state.myPostings.length}',
              enabled: user != null,
              onTap: () => Routes.openMyPostings(context)),
          _Item(Icons.add_circle_outline, 'Post a casting call / event',
              enabled: user != null,
              onTap: () => Routes.openPostOpportunity(context)),
        ]),
        const SizedBox(height: 16),
        _Group(title: 'Account', items: [
          _Item(Icons.notifications_none_rounded, 'Notifications',
              value: state.unreadCount > 0 ? '${state.unreadCount} new' : null,
              enabled: user != null,
              onTap: () => Routes.openNotifications(context)),
          _Item(Icons.settings_outlined, 'Settings', onTap: () => Routes.openSettings(context)),
          _Item(Icons.help_outline, 'Demo guide', onTap: () => _showDemoGuide(context)),
        ]),
        const SizedBox(height: 16),
        if (user != null)
          OutlineAction(
            label: 'Logout',
            icon: Icons.logout,
            color: AppColors.danger,
            borderColor: AppColors.danger.withValues(alpha: 0.4),
            onPressed: () => _logout(context),
          )
        else
          OutlineAction(label: 'Back to Welcome', icon: Icons.arrow_back, onPressed: () => Routes.goWelcome(context)),
        const SizedBox(height: 28),
        const Center(child: Wordmark(size: 11)),
        const SizedBox(height: 8),
        const Center(child: MonoLabel('v1.0.0 · demo build', color: AppColors.inkFaint, size: 9.5)),
      ]);
  }
}

class _Item {
  const _Item(this.icon, this.label, {this.onTap, this.value, this.enabled = true});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? value;
  final bool enabled;
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.items});
  final String title;
  final List<_Item> items;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: MonoLabel(title)),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(indent: 52),
              _Row(item: items[i]),
            ],
          ]),
        ),
      ]);
}

class _Row extends StatelessWidget {
  const _Row({required this.item});
  final _Item item;

  @override
  Widget build(BuildContext context) {
    final enabled = item.enabled;
    return Pressable(
      onTap: enabled
          ? item.onTap
          : () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.readState.isLoggedIn ? 'Create your profile first' : 'Log in to use this feature'),
                ),
              ),
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(children: [
            Icon(item.icon, size: 20, color: AppColors.inkMuted),
            const SizedBox(width: 16),
            Expanded(child: Text(item.label, style: AppText.ui(15, weight: FontWeight.w500))),
            if (item.value != null) ...[MonoLabel(item.value!, color: AppColors.brandText), const SizedBox(width: 6)],
            const Icon(Icons.chevron_right, size: 20, color: AppColors.inkFaint),
          ]),
        ),
      ),
    );
  }
}
