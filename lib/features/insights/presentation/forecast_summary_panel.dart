import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/date_utils.dart';
import 'package:kasku/core/money_format.dart';
import 'package:kasku/features/insights/presentation/forecast_presentation.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_tag.dart';
import 'package:kasku/ui/widgets/info_banner.dart';
import 'package:kasku/ui/widgets/key_value_row.dart';
import 'package:kasku/ui/widgets/loading_state.dart';

class ForecastSummaryPanel extends ConsumerWidget {
  const ForecastSummaryPanel({
    super.key,
    this.showBanner = false,
    this.onClose,
  });

  final bool showBanner;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecastState = ref.watch(forecastProvider);
    final now = ref.watch(clockProvider);

    return forecastState.when(
      loading: () => const LoadingState(),
      error: (error, stackTrace) => Text(
        'PROYEKSI GAGAL DIMUAT: $error',
        style: AppTypography.body(color: Palette.red),
      ),
      data: (forecast) {
        final tone = forecastTagTone(forecast.status);
        final tag = forecastStatusLabel(forecast.status);
        final message = forecastMessage(forecast);
        final nextAllowance = forecast.nextAllowance;
        final daysUntilAllowance = nextAllowance == null
            ? 0
            : _daysUntilAllowance(nextAllowance, now);

        if (showBanner) {
          return InfoBanner(
            tone: tone,
            tag: tag,
            message: message,
            onClose: onClose,
          );
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Spacing.cellTablet),
          decoration: BoxDecoration(
            color: Palette.bg,
            border: Border.all(color: Palette.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTag(text: tag, tone: tone),
              const SizedBox(height: Spacing.sectionGap),
              _runOutLabel(forecast),
              const SizedBox(height: Spacing.controlGap),
              Text(message, style: AppTypography.body(color: Palette.muted)),
              const SizedBox(height: Spacing.sectionGap),
              KeyValueRow(
                label: 'SISA BUDGET',
                value: formatMoney(forecast.remainingRp),
              ),
              KeyValueRow(
                label: 'BATAS AMAN/HARI',
                value: formatMoney(forecast.safeDailyBudgetRp),
              ),
              KeyValueRow(
                label: 'UANG SAKU MASUK',
                value: '$daysUntilAllowance HARI',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _runOutLabel(Forecast forecast) {
    final runOut = forecast.runOutDate;
    return Text(
      forecast.isOverspent
          ? 'HABIS'
          : runOut == null
          ? '—'
          : formatShortDate(runOut),
      style: AppTypography.amount(size: Spacing.fontAmountKpi),
    );
  }

  int _daysUntilAllowance(DateTime nextAllowance, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final allowanceDay = DateTime(
      nextAllowance.year,
      nextAllowance.month,
      nextAllowance.day,
    );
    return allowanceDay.difference(today).inDays;
  }
}
