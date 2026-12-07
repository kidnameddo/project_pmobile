import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label.toUpperCase(), style: AppTypography.label()),
        const SizedBox(width: Spacing.controlGap),
        PopupMenuButton<String>(
          initialValue: value,
          onSelected: onChanged,
          color: Palette.surface,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          itemBuilder: (context) => options
              .map(
                (option) => PopupMenuItem(
                  value: option,
                  child: Text(
                    option,
                    style: AppTypography.mono(size: Spacing.fontMonoDefault),
                  ),
                ),
              )
              .toList(),
          child: Container(
            height: Spacing.tabletControlHeight,
            padding: const EdgeInsets.symmetric(horizontal: Spacing.controlGap),
            decoration: BoxDecoration(
              border: Border.all(color: Palette.line),
              color: Palette.surface,
            ),
            child: Row(
              children: [
                Text(
                  value,
                  style: AppTypography.mono(size: Spacing.fontMonoDefault),
                ),
                const SizedBox(width: Spacing.controlGap),
                const Icon(
                  LucideIcons.chevronDown,
                  size: Spacing.iconSmall,
                  color: Palette.muted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
