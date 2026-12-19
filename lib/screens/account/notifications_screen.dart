import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/app_notification.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final items = state.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (state.unreadCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: LinkText('Mark all read', size: 13, onTap: state.markAllRead),
            )
          else if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: LinkText('Clear', size: 13, color: AppColors.inkMuted, onTap: state.clearNotifications),
            ),
        ],
      ),
      body: items.isEmpty
          ? const Center(
              child: EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'You’re all caught up',
                message: 'Profile approvals, updates and featured alerts will appear here.',
              ),
            )
          : ListView(padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom), children: [
              const DemoRibbon(text: 'Sample notifications for demo purposes'),
              const SizedBox(height: 16),
              for (final n in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Dismissible(
                    key: ValueKey(n.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => state.markRead(n.id),
                    confirmDismiss: (_) async {
                      state.markRead(n.id);
                      return false; // swipe = mark read
                    },
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const MonoLabel('Mark read', color: AppColors.brandText),
                    ),
                    child: _Tile(n: n, onTap: () => state.markRead(n.id)),
                  ),
                ),
            ]),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.n, required this.onTap});
  final AppNotification n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, tint, color) = switch (n.kind) {
      NotificationKind.approval => (Icons.verified_outlined, AppColors.tintGreen, AppColors.inkGreen),
      NotificationKind.featured => (Icons.star_outline_rounded, AppColors.brandTint, AppColors.brandText),
      NotificationKind.update => (Icons.edit_note, AppColors.surfaceAlt, AppColors.ink),
      NotificationKind.rejected => (Icons.error_outline, AppColors.tintRose, AppColors.inkRose),
      NotificationKind.system => (Icons.info_outline_rounded, AppColors.surfaceAlt, AppColors.inkMuted),
      NotificationKind.casting => (Icons.campaign_outlined, AppColors.tintViolet, AppColors.inkViolet),
      NotificationKind.application => (Icons.assignment_turned_in_outlined, AppColors.tintBlue, AppColors.inkBlue),
    };
    return Pressable(
      onTap: () {
        onTap();
        if (n.opportunityId != null) Routes.openOpportunity(context, n.opportunityId!);
      },
      child: AnimatedContainer(
        duration: Motion.medium,
        curve: Motion.ease,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: n.read ? AppColors.surface : AppColors.brandTint.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: n.read ? AppColors.border : AppColors.brand.withValues(alpha: 0.5)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(n.title, style: AppText.ui(14.5, weight: FontWeight.w600))),
                MonoLabel(Fmt.ago(n.time), size: 9.5),
              ]),
              const SizedBox(height: 4),
              Text(n.body, style: AppText.ui(13, color: AppColors.inkMuted)),
            ]),
          ),
          if (!n.read) ...[
            const SizedBox(width: 8),
            Container(
              margin: const EdgeInsets.only(top: 6),
              width: 7,
              height: 7,
              decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
            ),
          ],
        ]),
      ),
    );
  }
}
