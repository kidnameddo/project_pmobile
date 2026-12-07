import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/core/date_utils.dart' as date_utils;
import 'package:kasku/features/insights/domain/statistics_data.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/ml/category.dart';

final statisticsProvider = Provider<AsyncValue<StatisticsData>>((ref) {
  final transactionsState = ref.watch(transactionsProvider);
  final settingsState = ref.watch(appSettingsProvider);
  final forecastState = ref.watch(forecastProvider);
  final now = ref.watch(clockProvider);

  return transactionsState.when(
    loading: () => const AsyncLoading(),
    error: AsyncError.new,
    data: (transactions) => settingsState.when(
      loading: () => const AsyncLoading(),
      error: AsyncError.new,
      data: (settings) => forecastState.when(
        loading: () => const AsyncLoading(),
        error: AsyncError.new,
        data: (forecast) => AsyncData(
          _createStatisticsData(
            transactions: transactions,
            settings: settings,
            forecast: forecast,
            now: now,
          ),
        ),
      ),
    ),
  );
});

StatisticsData _createStatisticsData({
  required List<Transaction> transactions,
  required AppSettings settings,
  required Forecast forecast,
  required DateTime now,
}) {
  final cycleStart = date_utils.cycleStart(settings.cycleStartDay, now);
  final startDay = _dateOnly(cycleStart);
  final today = _dateOnly(now);
  final todayIndex = today.difference(startDay).inDays;
  final cycleTransactions = transactions.where((transaction) {
    final date = _dateOnly(transaction.createdAt);
    return !date.isBefore(startDay) && !date.isAfter(today);
  });
  final categoryTotals = {for (final category in Category.values) category: 0};
  final dailyTotals = <int, int>{};

  for (final transaction in cycleTransactions) {
    categoryTotals.update(
      transaction.category,
      (amount) => amount + transaction.amountRp,
    );
    final dayIndex = _dateOnly(transaction.createdAt)
        .difference(startDay)
        .inDays;
    dailyTotals.update(
      dayIndex,
      (amount) => amount + transaction.amountRp,
      ifAbsent: () => transaction.amountRp,
    );
  }

  var total = 0;
  var maximumObserved = 0;
  final cumulativeSpending = <CumulativeSpendingPoint>[];
  for (var dayIndex = 0; dayIndex <= todayIndex; dayIndex++) {
    total += dailyTotals[dayIndex] ?? 0;
    if (total > maximumObserved) maximumObserved = total;
    cumulativeSpending.add(
      CumulativeSpendingPoint(dayIndex: dayIndex, amountRp: total),
    );
  }

  final runOutDate = forecast.runOutDate;
  final projectedSpending = <CumulativeSpendingPoint>[];
  var maximumDayIndex = todayIndex < 1 ? 1 : todayIndex;
  if (runOutDate != null &&
      forecast.status != ForecastStatus.insufficient &&
      !forecast.isOverspent) {
    final runOutIndex = _dateOnly(runOutDate).difference(startDay).inDays;
    if (!runOutDate.isBefore(today)) {
      projectedSpending
        ..add(
          CumulativeSpendingPoint(
            dayIndex: todayIndex,
            amountRp: forecast.spentSoFarRp,
          ),
        )
        ..add(
          CumulativeSpendingPoint(
            dayIndex: runOutIndex,
            amountRp: settings.monthlyAllowanceRp,
          ),
        );
      if (runOutIndex > maximumDayIndex) maximumDayIndex = runOutIndex;
    }
  }

  return StatisticsData(
    categorySpending: List.unmodifiable([
      for (final category in Category.values)
        CategorySpending(
          category: category,
          amountRp: categoryTotals[category] ?? 0,
        ),
    ]),
    cumulativeSpending: List.unmodifiable(cumulativeSpending),
    projectedSpending: List.unmodifiable(projectedSpending),
    cycleStart: startDay,
    runOutDate: runOutDate,
    forecastStatus: forecast.status,
    monthlyAllowanceRp: settings.monthlyAllowanceRp,
    maximumAmountRp: maximumObserved > settings.monthlyAllowanceRp
        ? maximumObserved
        : settings.monthlyAllowanceRp,
    maximumDayIndex: maximumDayIndex,
    hasTransactions: categoryTotals.values.any((amount) => amount > 0),
  );
}

DateTime _dateOnly(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}
