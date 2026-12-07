import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/core/date_utils.dart' as date_utils;
import 'package:kasku/features/insights/domain/home_summary.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/ml/category.dart';

const _categoryBudgetPercent = <Category, int>{
  Category.food: 25,
  Category.transport: 12,
  Category.housing: 30,
  Category.shopping: 10,
  Category.entertainment: 7,
  Category.education: 7,
  Category.health: 5,
  Category.other: 4,
};

final homeSummaryProvider = Provider<AsyncValue<HomeSummary>>((ref) {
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
          _createSummary(
            transactions: transactions,
            allowanceRp: settings.monthlyAllowanceRp,
            cycleStartDay: settings.cycleStartDay,
            forecast: forecast,
            now: now,
          ),
        ),
      ),
    ),
  );
});

HomeSummary _createSummary({
  required List<Transaction> transactions,
  required int allowanceRp,
  required int cycleStartDay,
  required Forecast forecast,
  required DateTime now,
}) {
  final start = date_utils.cycleStart(cycleStartDay, now);
  final today = DateTime(now.year, now.month, now.day);
  final cycleTransactions = transactions.where((transaction) {
    final local = transaction.createdAt.toLocal();
    final date = DateTime(local.year, local.month, local.day);
    return !date.isBefore(start) && !date.isAfter(today);
  }).toList();
  final spentToday = cycleTransactions
      .where((transaction) {
        final local = transaction.createdAt.toLocal();
        return local.year == now.year &&
            local.month == now.month &&
            local.day == now.day;
      })
      .fold<int>(0, (total, transaction) => total + transaction.amountRp);
  final days = today.difference(start).inDays + 1;
  final categories = [
    for (final category in Category.values)
      _createCategorySummary(
        category: category,
        transactions: cycleTransactions,
        allowanceRp: allowanceRp,
        days: days,
      ),
  ];
  final latest = List<Transaction>.of(transactions)
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  return HomeSummary(
    monthlyAllowanceRp: allowanceRp,
    remainingRp: forecast.remainingRp,
    spentTodayRp: spentToday,
    averageDailySpendRp: forecast.spentSoFarRp ~/ days,
    categories: List.unmodifiable(categories),
    latestTransactions: List.unmodifiable(latest.take(5)),
    forecast: forecast,
  );
}

CategorySummary _createCategorySummary({
  required Category category,
  required List<Transaction> transactions,
  required int allowanceRp,
  required int days,
}) {
  final matching = transactions
      .where((transaction) => transaction.category == category)
      .toList();
  final used = matching.fold<int>(
    0,
    (total, transaction) => total + transaction.amountRp,
  );
  final percent = _categoryBudgetPercent[category] ?? 0;

  return CategorySummary(
    category: category,
    usedRp: used,
    budgetRp: allowanceRp * percent ~/ 100,
    transactionCount: matching.length,
    dailyAverageRp: used ~/ days,
    lastSpentAt: matching.isEmpty
        ? null
        : matching
              .map((transaction) => transaction.createdAt)
              .reduce((a, b) => a.isAfter(b) ? a : b),
  );
}
