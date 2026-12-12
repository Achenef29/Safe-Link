import 'package:flutter/material.dart';

/// Horizontally scrolling single-select filter chips.
class ChipFilterBar extends StatelessWidget {
  const ChipFilterBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((option) {
          final isSelected = option == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(option),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: scheme.primary,
              backgroundColor: scheme.surface,
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: isSelected ? scheme.onPrimary : scheme.onSurface,
              ),
              side: BorderSide(
                color: isSelected ? scheme.primary : scheme.outlineVariant,
              ),
              onSelected: (_) => onSelected(option),
            ),
          );
        }).toList(),
      ),
    );
  }
}
