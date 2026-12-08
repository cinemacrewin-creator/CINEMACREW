import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../state/app_scope.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _language = 'English';
  String _quality = 'Auto';

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final s = state.settings;
    final loggedIn = state.isLoggedIn;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom), children: [
        _Group('Profile', [
          _Switch(
            'Profile visible in directory',
            'Hide your profile from search without deleting it',
            s.profileVisible,
            loggedIn ? (v) => state.updateSettings(s.copyWith(profileVisible: v)) : null,
          ),
          _Switch(
            'Show contact details',
            'Display your email and phone on your public profile',
            s.showContactDetails,
            loggedIn ? (v) => state.updateSettings(s.copyWith(showContactDetails: v)) : null,
          ),
        ]),
        _Group('Notifications', [
          _Switch('Profile approvals', 'When an admin reviews your profile', s.notifyApprovals,
              (v) => state.updateSettings(s.copyWith(notifyApprovals: v))),
          _Switch('Featured profile alerts', 'When you’re selected for a spotlight', s.notifyFeatured,
              (v) => state.updateSettings(s.copyWith(notifyFeatured: v))),
          _Switch('Tips & updates', 'Occasional product tips', s.notifyTips, (v) => state.updateSettings(s.copyWith(notifyTips: v))),
        ]),
        _Group('Playback & data', [
          _Switch('Autoplay showreels', 'Start reels as soon as the screening room opens', s.autoplayReels,
              (v) => state.updateSettings(s.copyWith(autoplayReels: v))),
          _Switch('Data saver', 'Load lower-resolution images on mobile data', s.dataSaver,
              (v) => state.updateSettings(s.copyWith(dataSaver: v))),
          _Tap('Reel quality', _quality, () async {
            final v = await showOptionSheet(context, title: 'Reel quality', options: const ['Auto', '4K', '1080p', '720p'], selected: _quality);
            if (v != null) setState(() => _quality = v);
          }),
        ]),
        _Group('General', [
          _Tap('App language', _language, () async {
            final v = await showOptionSheet(context,
                title: 'App language', options: const ['English', 'हिन्दी', 'తెలుగు', 'தமிழ்', 'മലയാളം'], selected: _language);
            if (v != null) {
              setState(() => _language = v);
              _toast('Language preference saved (demo — UI stays in English)');
            }
          }),
          _Tap('Change password', '', loggedIn ? () => _toast('Password change is not available in the demo') : null),
          _Tap('Clear shortlist', '${state.shortlist.length}', state.shortlist.isEmpty
              ? null
              : () {
                  for (final id in state.shortlistIds.toList()) {
                    state.toggleShortlist(id);
                  }
                  _toast('Shortlist cleared');
                }),
        ]),
        _Group('About', [
          _Tap('Terms & privacy', '', () => _toast('Demo build — no data leaves this device')),
          const _Tap('Version', '1.0.0 · DEMO', null),
        ]),
        const SizedBox(height: 8),
        const DemoRibbon(text: 'Settings are kept in memory for this session only'),
      ]),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.children);
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: MonoLabel(title)),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              for (var i = 0; i < children.length; i++) ...[if (i > 0) const Divider(), children[i]],
            ]),
          ),
        ]),
      );
}

class _Switch extends StatelessWidget {
  const _Switch(this.title, this.subtitle, this.value, this.onChanged);
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onChanged == null ? 0.45 : 1,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.ui(15, weight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.ui(12.5, color: AppColors.inkMuted)),
              ]),
            ),
            Switch(value: value, onChanged: onChanged),
          ]),
        ),
      );
}

class _Tap extends StatelessWidget {
  const _Tap(this.title, this.value, this.onTap);
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(children: [
            Expanded(child: Text(title, style: AppText.ui(15, weight: FontWeight.w500))),
            if (value.isNotEmpty) MonoLabel(value, color: AppColors.brandText),
            if (onTap != null) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.chevron_right, size: 20, color: AppColors.inkFaint)),
          ]),
        ),
      );
}
