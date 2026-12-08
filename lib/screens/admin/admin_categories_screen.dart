import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/mock/sample_media.dart';
import '../../data/models/craft_category.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  static const _iconChoices = [
    Icons.movie_outlined, Icons.lightbulb_outline, Icons.camera_roll_outlined, Icons.color_lens_outlined,
    Icons.headphones_outlined, Icons.local_movies_outlined, Icons.construction_outlined, Icons.school_outlined,
  ];

  Future<void> _rename(BuildContext context, CraftCategory c) async {
    final ctrl = TextEditingController(text: c.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename category'),
        content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'Category name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Save')),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null && name.trim().isNotEmpty && context.mounted) {
      await context.readState.renameCategory(c.id, name);
    }
  }

  Future<void> _add(BuildContext context) async {
    final ctrl = TextEditingController();
    var icon = _iconChoices.first;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('New category', style: AppText.heading(20)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. Casting Directors'),
            ),
            const SizedBox(height: 16),
            Text('ICON', style: AppText.tech(10.5)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final ic in _iconChoices)
                RoundIconButton(icon: ic, active: ic == icon, size: 44, onPressed: () => set(() => icon = ic)),
            ]),
            const SizedBox(height: 20),
            GoldButton(
              label: 'Add category',
              onPressed: () {
                if (ctrl.text.trim().length < 3) return;
                Navigator.pop(ctx, true);
              },
            ),
          ]),
        ),
      ),
    );
    final name = ctrl.text;
    ctrl.dispose();
    if (ok == true && context.mounted) {
      final names = SampleMedia.workNames;
      await context.readState.addCategory(name, icon, SampleMedia.work(names[Random().nextInt(names.length)]));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('“${name.trim()}” added to Explore')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final cats = state.allCategories;
    final active = cats.where((c) => c.isActive).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage categories')),
      body: ListView(padding: EdgeInsets.fromLTRB(16, 4, 16, 110 + MediaQuery.paddingOf(context).bottom), children: [
        MonoLabel('${cats.length} categories · $active visible in Explore'),
        const SizedBox(height: 12),
        for (var i = 0; i < cats.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Opacity(
              opacity: cats[i].isActive ? 1 : 0.5,
              child: SurfaceCard(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                child: Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(cats[i].icon, size: 20, color: AppColors.brandText),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Pressable(
                      onTap: () => Routes.openListing(context, craftId: cats[i].id),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(cats[i].name, style: AppText.ui(14.5, weight: FontWeight.w600)),
                        MonoLabel(
                          'C${(i + 1).toString().padLeft(2, '0')} · ${state.countInCategory(cats[i].id)} listed${cats[i].isCustom ? ' · custom' : ''}',
                          size: 9.5,
                        ),
                      ]),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Rename',
                    icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.inkMuted),
                    onPressed: () => _rename(context, cats[i]),
                  ),
                  Switch(value: cats[i].isActive, onChanged: (_) => state.toggleCategory(cats[i].id)),
                ]),
              ),
            ),
          ),
      ]),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GoldButton(label: 'Add category', icon: Icons.add, onPressed: () => _add(context)),
      ),
    );
  }
}
