import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/date_utils.dart';
import 'package:kasku/core/money_format.dart';
import 'package:kasku/features/insights/domain/home_summary.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/ui/widgets/category_cell.dart';
import 'package:kasku/ui/widgets/app_tag.dart';
import 'package:kasku/ui/widgets/hairline_grid.dart';

class HomeCategoryGrid extends StatelessWidget {
  const HomeCategoryGrid({
    super.key,
    required this.categories,
    required this.onCategorySelected,
  });

  final List<CategorySummary> categories;
  final ValueChanged<Category> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return HairlineGrid(
      phoneColumns: 1,
      tabletColumns: 3,
      wideColumns: 4,
      children: [for (final item in categories) _buildCategoryCell(item)],
    );
  }

  Widget _buildCategoryCell(CategorySummary item) {
    final fraction = item.budgetRp <= 0
        ? (item.usedRp > 0 ? 1.0 : 0.0)
        : item.usedRp / item.budgetRp;
    final tone = _statusTone(fraction);
    final status = switch (tone) {
      AppTagTone.success => 'AMAN',
      AppTagTone.warning => 'WASPADA',
      AppTagTone.danger => 'BAHAYA',
      _ => 'AMAN',
    };

    return CategoryCell(
      name: item.category.label,
      icon: item.category.icon,
      description: '${item.transactionCount} transaksi siklus ini',
      usedRp: item.usedRp,
      budgetRp: item.budgetRp,
      status: status,
      statusTone: tone,
      usage: fraction,
      dailyAverage: formatMoney(item.dailyAverageRp),
      lastSpent: _lastSpent(item.lastSpentAt),
      onTap: () => onCategorySelected(item.category),
      onHistory: () => onCategorySelected(item.category),
    );
  }

  String _lastSpent(DateTime? date) =>
      date == null ? '—' : formatShortDate(date);

  AppTagTone _statusTone(double fraction) {
    if (fraction >= 1) return AppTagTone.danger;
    if (fraction >= 0.9) return AppTagTone.warning;
    return AppTagTone.success;
  }
}
