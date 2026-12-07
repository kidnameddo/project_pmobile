import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/date_utils.dart';
import 'package:kasku/core/money_format.dart';
import 'package:kasku/features/insights/domain/home_summary.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/ui/widgets/hairline_grid.dart';
import 'package:kasku/ui/widgets/stat_cell.dart';

class HomeKpiGrid extends StatelessWidget {
  const HomeKpiGrid({super.key, required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final forecast = summary.forecast;

    return HairlineGrid(
      phoneColumns: 2,
      tabletColumns: 4,
      wideColumns: 4,
      children: [
        StatCell(
          label: 'SISA BUDGET',
          value: formatMoney(summary.remainingRp),
          delta: summary.forecast.isOverspent
              ? 'MELEBIHI UANG SAKU'
              : 'BATAS AMAN ${formatMoney(forecast.safeDailyBudgetRp)}/HARI',
          tone: summary.forecast.isOverspent ? Palette.red : Palette.muted,
        ),
        StatCell(
          label: 'TERPAKAI HARI INI',
          value: formatMoney(summary.spentTodayRp),
        ),
        StatCell(
          label: 'RATA-RATA/HARI',
          value: formatMoney(summary.averageDailySpendRp),
        ),
        StatCell(
          label: 'PROYEKSI HABIS',
          value: _forecastValue(forecast),
          delta: _forecastDelta(forecast),
          tone: _forecastTone(forecast.status),
        ),
      ],
    );
  }

  String _forecastValue(Forecast forecast) {
    if (forecast.isOverspent) return 'HABIS';
    if (forecast.status == ForecastStatus.insufficient) return '—';
    if (forecast.status == ForecastStatus.safe) return 'AMAN';
    final runOutDate = forecast.runOutDate;
    return runOutDate == null ? '—' : formatShortDate(runOutDate);
  }

  String? _forecastDelta(Forecast forecast) {
    if (forecast.isOverspent) return null;
    if (forecast.status == ForecastStatus.insufficient) {
      return 'DATA BELUM CUKUP';
    }
    if (forecast.status == ForecastStatus.safe) {
      final nextAllowance = forecast.nextAllowance;
      return nextAllowance == null ? null : formatShortDate(nextAllowance);
    }
    final runOutDate = forecast.runOutDate;
    final nextAllowance = forecast.nextAllowance;
    if (runOutDate == null || nextAllowance == null) return null;
    final days = nextAllowance.difference(runOutDate).inDays;
    return '$days HARI SEBELUM UANG SAKU';
  }

  Color _forecastTone(ForecastStatus status) => switch (status) {
    ForecastStatus.safe => Palette.green,
    ForecastStatus.warning => Palette.amber,
    ForecastStatus.danger => Palette.red,
    ForecastStatus.insufficient => Palette.accent,
  };
}
