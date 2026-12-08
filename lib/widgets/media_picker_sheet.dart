import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import 'buttons.dart';
import 'media.dart';

/// Mock "photo library" picker. Shows bundled sample images instead of the
/// device gallery so the demo stays offline. Replace with `image_picker`
/// once real uploads are wired up.
Future<List<String>?> showMockMediaPicker(
  BuildContext context, {
  required List<String> library,
  int maxSelection = 1,
  String title = 'Choose photo',
  List<String> exclude = const [],
}) =>
    showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PickerSheet(
        library: library.where((e) => !exclude.contains(e)).toList(),
        max: maxSelection,
        title: title,
      ),
    );

class _PickerSheet extends StatefulWidget {
  const _PickerSheet({required this.library, required this.max, required this.title});
  final List<String> library;
  final int max;
  final String title;

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  final List<String> _selected = [];

  void _toggle(String p) {
    setState(() {
      if (_selected.contains(p)) {
        _selected.remove(p);
      } else if (widget.max == 1) {
        _selected
          ..clear()
          ..add(p);
      } else if (_selected.length < widget.max) {
        _selected.add(p);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You can add ${widget.max} more photo${widget.max == 1 ? '' : 's'} (10 max).')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.title, style: AppText.heading(20)),
                const SizedBox(height: 4),
                Text(
                  'DEMO LIBRARY · ${widget.max > 1 ? 'SELECT UP TO ${widget.max}' : 'SELECT ONE'}',
                  style: AppText.tech(10),
                ),
              ]),
            ),
            Text('${_selected.length}/${widget.max}', style: AppText.tech(12, color: AppColors.brandText)),
          ]),
        ),
        Expanded(
          child: GridView.builder(
            controller: scroll,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemCount: widget.library.length,
            itemBuilder: (_, i) {
              final p = widget.library[i];
              final idx = _selected.indexOf(p);
              final sel = idx >= 0;
              return Pressable(
                onTap: () => _toggle(p),
                borderRadius: 8,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(fit: StackFit.expand, children: [
                    CinemaImage(p, cacheWidth: 130),
                    AnimatedContainer(
                      duration: Motion.medium,
                      curve: Motion.ease,
                      decoration: BoxDecoration(
                        color: sel ? AppColors.shade.withValues(alpha: 0.35) : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: sel ? AppColors.brand : Colors.transparent, width: 2),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: AnimatedContainer(
                        duration: Motion.fast,
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: sel ? AppColors.brandGradient : null,
                          color: sel ? null : AppColors.shade.withValues(alpha: 0.4),
                          border: Border.all(color: sel ? AppColors.brand : AppColors.onMedia),
                        ),
                        child: sel
                            ? Text(widget.max == 1 ? '✓' : '${idx + 1}',
                                style: AppText.ui(11, weight: FontWeight.w700, color: AppColors.shade))
                            : null,
                      ),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: GoldButton(
              label: _selected.isEmpty ? 'Select photos' : 'Use ${_selected.length} photo${_selected.length == 1 ? '' : 's'}',
              onPressed: _selected.isEmpty ? null : () => Navigator.pop(context, List<String>.from(_selected)),
            ),
          ),
        ),
      ]),
    );
  }
}
