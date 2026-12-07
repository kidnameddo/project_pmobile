import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/features/insights/presentation/forecast_summary_panel.dart';
import 'package:kasku/features/transactions/presentation/transaction_selection_panel.dart';
import 'package:kasku/ui/widgets/skeleton/busy_overlay.dart';
import 'package:kasku/ui/widgets/skeleton/panel_skeleton.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

class RightPanel extends ConsumerWidget {
  const RightPanel({super.key, this.showSelection = false});

  final bool showSelection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecastState = ref.watch(forecastProvider);
    return Container(
      width: Spacing.rightPanelWidth,
      decoration: const BoxDecoration(
        color: Palette.surface,
        border: Border(left: BorderSide(color: Palette.line)),
      ),
      child: BusyOverlay(
        loading: forecastState.isLoading,
        skeleton: const Padding(
          padding: EdgeInsets.all(Spacing.pageTablet),
          child: PanelSkeleton(),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.pageTablet),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PROYEKSI BULAN INI', style: AppTypography.label()),
              const SizedBox(height: Spacing.sectionGap),
              const ForecastSummaryPanel(),
              if (showSelection) ...[
                const SizedBox(height: Spacing.sectionGap),
                const Divider(height: Spacing.hairline, color: Palette.line),
                const SizedBox(height: Spacing.sectionGap),
                const TransactionSelectionPanel(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
