import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../data/models/craft_category.dart';
import 'buttons.dart';
import 'media.dart';

const _tints = [
  (AppColors.brandTint, AppColors.brandText),
  (AppColors.tintBlue, AppColors.inkBlue),
  (AppColors.tintGreen, AppColors.inkGreen),
  (AppColors.tintRose, AppColors.inkRose),
  (AppColors.tintViolet, AppColors.inkViolet),
];

(Color, Color) craftTint(int index) => _tints[index % _tints.length];

/// BookMyShow-style poster tile: portrait image with the craft icon badge,
/// title and count underneath.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.count,
    required this.index,
    required this.cover,
    this.onTap,
  });
  final CraftCategory category;
  final int count;
  final int index;
  final String cover;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (tint, ink) = craftTint(index);
    return Pressable(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 3 / 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(fit: StackFit.expand, children: [
              CinemaImage(cover, cacheWidth: 140, alignment: const Alignment(0, -0.3)),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [Color(0x990A0A0C), Color(0x000A0A0C)],
                  ),
                ),
              ),
              Positioned(
                left: 8,
                top: 8,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(10)),
                  child: Icon(category.icon, color: ink, size: 17),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 7,
                child: Text('$count listed', style: AppText.ui(11, weight: FontWeight.w700, color: AppColors.onMedia)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 6),
        if (category.name.contains(' '))
          Text(category.name,
              maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.ui(12.5, weight: FontWeight.w700, height: 1.25))
        else
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(category.name, maxLines: 1, style: AppText.ui(12.5, weight: FontWeight.w700, height: 1.25)),
          ),
      ]),
    );
  }
}

/// Compact round icon for the home screen's horizontal craft strip
/// (BookMyShow-style category tabs).
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category, required this.index, this.onTap});
  final CraftCategory category;
  final int index;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (tint, ink) = craftTint(index);
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
            child: Icon(category.icon, color: ink, size: 24),
          ),
          const SizedBox(height: 6),
          if (!category.name.contains(' '))
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(category.name, maxLines: 1, style: AppText.ui(11.5, weight: FontWeight.w600, height: 1.25)),
            )
          else
            Text(category.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppText.ui(11.5, weight: FontWeight.w600, height: 1.25)),
        ]),
      ),
    );
  }
}
