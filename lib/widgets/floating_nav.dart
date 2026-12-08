import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/motion.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';

class NavItem {
  const NavItem(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Flat Material 3 bottom bar (64px) with a gold pill behind the active icon.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.items, required this.index, required this.onChanged, this.badges = const {}});
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final Map<int, bool> badges;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.bg,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: items[i].label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onChanged(i);
                      },
                      child: _NavButton(item: items[i], active: i == index, badge: badges[i] ?? false),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      );
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.active, required this.badge});
  final NavItem item;
  final bool active;
  final bool badge;

  @override
  Widget build(BuildContext context) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Stack(clipBehavior: Clip.none, children: [
          AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.ease,
            width: active ? 54 : 40,
            height: 30,
            decoration: BoxDecoration(
              color: active ? AppColors.brand : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(active ? item.activeIcon : item.icon, size: 22, color: active ? AppColors.onBrand : AppColors.inkMuted),
          ),
          if (badge)
            Positioned(
              right: active ? 8 : 6,
              top: 2,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 4),
        Text(item.label,
            maxLines: 1,
            style: AppText.ui(11, weight: active ? FontWeight.w700 : FontWeight.w500, color: active ? AppColors.ink : AppColors.inkMuted)),
      ]);
}
