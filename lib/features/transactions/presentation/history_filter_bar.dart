import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_icon_button.dart';
import 'package:kasku/ui/widgets/search_field.dart';
import 'package:kasku/ui/widgets/select_field.dart';

class HistoryMonthOption {
  const HistoryMonthOption({required this.value, required this.label});

  final String value;
  final String label;
}

class HistoryFilterBar extends StatelessWidget {
  const HistoryFilterBar({
    super.key,
    required this.categoryValue,
    required this.monthValue,
    required this.monthOptions,
    required this.controller,
    required this.focusNode,
    required this.onCategoryChanged,
    required this.onMonthChanged,
    required this.onQueryChanged,
  });

  final String categoryValue;
  final String monthValue;
  final List<HistoryMonthOption> monthOptions;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<String> onQueryChanged;

  List<String> get _categoryOptions => [
    'SEMUA KATEGORI',
    for (final category in Category.values) category.label,
  ];

  List<String> get _monthLabels => [
    'SEMUA BULAN',
    for (final month in monthOptions) month.label,
  ];

  void _showFilters(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Palette.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.pagePhone),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FILTER RIWAYAT', style: AppTypography.label()),
              const SizedBox(height: Spacing.sectionGap),
              SelectField(
                label: 'BULAN',
                value: monthValue,
                options: _monthLabels,
                onChanged: onMonthChanged,
              ),
              const SizedBox(height: Spacing.sectionGap),
              SelectField(
                label: 'KATEGORI',
                value: categoryValue,
                options: _categoryOptions,
                onChanged: onCategoryChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 800;
    final search = Expanded(
      child: SearchField(
        controller: controller,
        focusNode: focusNode,
        autofocus: focusNode.hasFocus,
        onChanged: onQueryChanged,
      ),
    );

    if (phone) {
      return Row(
        children: [
          search,
          const SizedBox(width: Spacing.controlGap),
          AppIconButton(
            icon: LucideIcons.listFilter,
            tooltip: 'Filter riwayat',
            onPressed: () => _showFilters(context),
          ),
        ],
      );
    }

    return Row(
      children: [
        SelectField(
          label: 'BULAN',
          value: monthValue,
          options: _monthLabels,
          onChanged: onMonthChanged,
        ),
        const SizedBox(width: Spacing.controlGap),
        SelectField(
          label: 'KATEGORI',
          value: categoryValue,
          options: _categoryOptions,
          onChanged: onCategoryChanged,
        ),
        const SizedBox(width: Spacing.controlGap),
        search,
      ],
    );
  }
}
