import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/insights/domain/home_summary.dart';
import 'package:kasku/features/insights/presentation/forecast_banner.dart';
import 'package:kasku/features/insights/presentation/home_category_grid.dart';
import 'package:kasku/features/insights/presentation/home_kpi_grid.dart';
import 'package:kasku/features/insights/presentation/home_latest_transactions.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/section_heading.dart';

class HomeOverviewContent extends StatelessWidget {
  const HomeOverviewContent({
    super.key,
    required this.summary,
    required this.forecastVisible,
    required this.onCloseForecast,
    required this.onAdd,
  });

  final HomeSummary summary;
  final bool forecastVisible;
  final VoidCallback onCloseForecast;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;

    return SingleChildScrollView(
      padding: EdgeInsets.all(phone ? Spacing.pagePhone : Spacing.pageTablet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: SectionHeading(title: 'BERANDA')),
              if (!phone)
                AppButton(
                  label: 'CATAT',
                  variant: AppButtonVariant.solid,
                  leadingIcon: LucideIcons.plus,
                  onPressed: onAdd,
                ),
            ],
          ),
          const SizedBox(height: Spacing.sectionGap),
          if (forecastVisible) ...[
            ForecastBanner(
              forecast: summary.forecast,
              onClose: onCloseForecast,
            ),
            const SizedBox(height: Spacing.sectionGap),
          ],
          const SectionHeading(title: 'RINGKASAN BULAN INI'),
          HomeKpiGrid(summary: summary),
          const SizedBox(height: Spacing.sectionGap),
          const SectionHeading(title: 'PENGELUARAN PER KATEGORI'),
          HomeCategoryGrid(
            categories: summary.categories,
            onCategorySelected: (category) =>
                context.go('/riwayat?category=${category.name}'),
          ),
          const SizedBox(height: Spacing.sectionGap),
          HomeLatestTransactions(
            transactions: summary.latestTransactions,
            onShowAll: () => context.go('/riwayat'),
            onSelected: (id) => context.go('/riwayat?selected=$id'),
          ),
        ],
      ),
    );
  }
}
