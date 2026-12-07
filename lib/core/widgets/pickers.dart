import 'package:flutter/material.dart';
import '../theme/app_icons.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'pressable.dart';

/// Bottom sheet with a search box and a list; returns the picked item.
Future<String?> showSearchPicker(
  BuildContext context, {
  required String title,
  required List<String> items,
  String? selected,
  String hint = 'Search',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _SearchPicker(title: title, items: items, selected: selected, hint: hint),
  );
}

class _SearchPicker extends StatefulWidget {
  final String title;
  final List<String> items;
  final String? selected;
  final String hint;
  const _SearchPicker({required this.title, required this.items, this.selected, required this.hint});

  @override
  State<_SearchPicker> createState() => _SearchPickerState();
}

class _SearchPickerState extends State<_SearchPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final items = widget.items.where((i) => i.toLowerCase().contains(_q.toLowerCase())).toList();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.78,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(widget.title, style: AppText.title),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                autofocus: widget.items.length > 8,
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass, size: 20),
                  fillColor: AppColors.gray100,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: const BorderSide(color: AppColors.blue, width: 1.4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? Center(child: Text('Nothing matches “$_q”', style: AppText.bodySecondary))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final item = items[i];
                        final sel = item == widget.selected;
                        return Pressable(
                          pressedScale: 0.98,
                          onTap: () => Navigator.pop(context, item),
                          semanticLabel: item,
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 52),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: sel ? AppColors.blueSoft : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(item,
                                      style: AppText.body.copyWith(
                                          fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                                          color: sel ? AppColors.blue : AppColors.ink)),
                                ),
                                if (sel) const Icon(PhosphorIconsBold.check, color: AppColors.blue, size: 20),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A form field that opens [showSearchPicker] when tapped.
class PickerField extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final IconData icon;
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder = 'Choose',
    this.icon = PhosphorIconsRegular.books,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.gray700)),
        const SizedBox(height: 8),
        Pressable(
          onTap: onTap,
          pressedScale: 0.98,
          semanticLabel: '$label: ${value ?? placeholder}',
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.gray200),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.gray600),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value ?? placeholder,
                    style: AppText.body.copyWith(
                      fontWeight: value == null ? FontWeight.w500 : FontWeight.w700,
                      color: value == null ? AppColors.gray400 : AppColors.ink,
                    ),
                  ),
                ),
                const Icon(PhosphorIconsRegular.caretDown, size: 18, color: AppColors.gray600),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
