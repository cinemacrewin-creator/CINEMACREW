import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import 'buttons.dart';

/// Search bar (slate with hairline border). Can act as a button when [onTap] is set.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.hint = 'Search name, craft, skill or city',
    this.onChanged,
    this.onTap,
    this.autofocus = false,
    this.focusNode,
    this.trailing,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool autofocus;
  final FocusNode? focusNode;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      readOnly: onTap != null,
      onTap: onTap,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppText.ui(15),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search, size: 20),
        suffixIcon: trailing,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
    return onTap == null ? field : Pressable(onTap: onTap, child: AbsorbPointer(child: field));
  }
}

/// Labelled form field used across auth and profile forms.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.obscure = false,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffix,
    this.textInputAction = TextInputAction.next,
    this.maxLength,
    this.onFieldSubmitted,
    this.autofillHints,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool obscure;
  final int maxLines;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputAction textInputAction;
  final int? maxLength;
  final ValueChanged<String>? onFieldSubmitted;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppText.tech(10.5)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            obscureText: obscure,
            maxLines: obscure ? 1 : maxLines,
            maxLength: maxLength,
            textInputAction: maxLines > 1 ? TextInputAction.newline : textInputAction,
            onFieldSubmitted: onFieldSubmitted,
            autofillHints: autofillHints,
            style: AppText.ui(15),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
              suffixIcon: suffix,
              counterStyle: AppText.tech(9.5, color: AppColors.inkFaint),
            ),
          ),
        ],
      );
}

/// Read-only field that opens a picker sheet (craft, city...).
class SelectField extends FormField<String> {
  SelectField({
    super.key,
    required String label,
    required String hint,
    required String? value,
    required String Function(String value) display,
    required Future<String?> Function() onPick,
    required ValueChanged<String> onChanged,
    IconData? icon,
    super.validator,
  }) : super(
          initialValue: value,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          builder: (field) {
            final v = value;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label.toUpperCase(), style: AppText.tech(10.5)),
              const SizedBox(height: 8),
              Pressable(
                onTap: () async {
                  final picked = await onPick();
                  if (picked != null) {
                    onChanged(picked);
                    field.didChange(picked);
                  }
                },
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: field.hasError ? AppColors.danger : AppColors.border),
                  ),
                  child: Row(children: [
                    if (icon != null) ...[Icon(icon, size: 20, color: AppColors.inkMuted), const SizedBox(width: 12)],
                    Expanded(
                      child: Text(
                        v == null ? hint : display(v),
                        overflow: TextOverflow.ellipsis,
                        style: AppText.ui(15, color: v == null ? AppColors.inkFaint : AppColors.ink),
                      ),
                    ),
                    const Icon(Icons.unfold_more, size: 20, color: AppColors.inkMuted),
                  ]),
                ),
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(field.errorText!, style: AppText.ui(12, color: AppColors.danger)),
                ),
            ]);
          },
        );
}

/// Generic option picker bottom sheet.
Future<String?> showOptionSheet(
  BuildContext context, {
  required String title,
  required List<String> options,
  String Function(String)? label,
  IconData Function(String)? icon,
  String? selected,
}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _OptionSheet(title: title, options: options, label: label, icon: icon, selected: selected),
    );

class _OptionSheet extends StatefulWidget {
  const _OptionSheet({required this.title, required this.options, this.label, this.icon, this.selected});
  final String title;
  final List<String> options;
  final String Function(String)? label;
  final IconData Function(String)? icon;
  final String? selected;

  @override
  State<_OptionSheet> createState() => _OptionSheetState();
}

class _OptionSheetState extends State<_OptionSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final lbl = widget.label ?? (s) => s;
    final items = widget.options.where((o) => lbl(o).toLowerCase().contains(_q.toLowerCase())).toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (ctx, scroll) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.title, style: AppText.heading(20)),
            if (widget.options.length > 8) ...[
              const SizedBox(height: 12),
              SearchField(hint: 'Search', onChanged: (v) => setState(() => _q = v)),
            ],
          ]),
        ),
        Expanded(
          child: ListView.separated(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (_, i) {
              final o = items[i];
              final sel = o == widget.selected;
              return Pressable(
                onTap: () => Navigator.pop(context, o),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.brand.withValues(alpha: 0.08) : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel ? AppColors.brand : AppColors.border),
                  ),
                  child: Row(children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon!(o), size: 20, color: sel ? AppColors.brand : AppColors.inkMuted),
                      const SizedBox(width: 12),
                    ],
                    Expanded(child: Text(lbl(o), style: AppText.ui(15, weight: FontWeight.w500))),
                    if (sel) const Icon(Icons.check, color: AppColors.brandDeep, size: 20),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

/// Free-text chip editor for skills / languages.
class ChipEditor extends StatefulWidget {
  const ChipEditor({super.key, required this.label, required this.values, required this.onChanged, this.hint, this.suggestions = const []});
  final String label;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final String? hint;
  final List<String> suggestions;

  @override
  State<ChipEditor> createState() => _ChipEditorState();
}

class _ChipEditorState extends State<ChipEditor> {
  final _ctrl = TextEditingController();

  void _add(String v) {
    final t = v.trim();
    if (t.isEmpty || widget.values.any((e) => e.toLowerCase() == t.toLowerCase())) {
      _ctrl.clear();
      return;
    }
    widget.onChanged([...widget.values, t]);
    _ctrl.clear();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.suggestions.where((s) => !widget.values.contains(s)).take(8).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.label.toUpperCase(), style: AppText.tech(10.5)),
      const SizedBox(height: 8),
      if (widget.values.isNotEmpty) ...[
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final v in widget.values)
            Container(
              padding: const EdgeInsets.only(left: 10, right: 4, top: 4, bottom: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(v, style: AppText.ui(13, weight: FontWeight.w500)),
                const SizedBox(width: 2),
                Pressable(
                  onTap: () => widget.onChanged([...widget.values]..remove(v)),
                  borderRadius: 12,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.close, size: 14, color: AppColors.inkMuted),
                  ),
                ),
              ]),
            ),
        ]),
        const SizedBox(height: 10),
      ],
      TextField(
        controller: _ctrl,
        style: AppText.ui(15),
        textInputAction: TextInputAction.done,
        onSubmitted: _add,
        decoration: InputDecoration(
          hintText: widget.hint ?? 'Type and press enter',
          suffixIcon: IconButton(icon: const Icon(Icons.add), onPressed: () => _add(_ctrl.text)),
        ),
      ),
      if (remaining.isNotEmpty) ...[
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final s in remaining)
            Pressable(
              onTap: () => _add(s),
              borderRadius: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text('+ $s', style: AppText.ui(12, color: AppColors.inkMuted)),
              ),
            ),
        ]),
      ],
    ]);
  }
}
