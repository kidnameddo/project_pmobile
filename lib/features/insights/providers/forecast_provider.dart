import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/core/date_utils.dart' as date_utils;
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ml/balance_forecaster.dart';

final clockProvider = Provider<DateTime>((ref) => DateTime.now());

final forecastProvider = Provider<AsyncValue<Forecast>>((ref) {
  final transactionState = ref.watch(transactionsProvider);
  final settingsState = ref.watch(appSettingsProvider);
  final now = ref.watch(clockProvider);

  return transactionState.when(
    loading: () => const AsyncLoading(),
    error: AsyncError.new,
    data: (transactions) => settingsState.when(
      loading: () => const AsyncLoading(),
      error: AsyncError.new,
      data: (settings) {
        final cycleStart = date_utils.cycleStart(settings.cycleStartDay, now);
        final nextAllowance = date_utils.nextAllowanceDate(
          settings.cycleStartDay,
          now,
        );
        final today = DateTime(now.year, now.month, now.day);
        final dailyTotals = <DateTime, int>{};
        for (final transaction in transactions) {
          final local = transaction.createdAt.toLocal();
          final day = DateTime(local.year, local.month, local.day);
          if (day.isBefore(cycleStart) || day.isAfter(today)) continue;
          dailyTotals.update(
            day,
            (amount) => amount + transaction.amountRp,
            ifAbsent: () => transaction.amountRp,
          );
        }

        return AsyncData(
          forecast(
            allowanceRp: settings.monthlyAllowanceRp,
            spends: [
              for (final entry in dailyTotals.entries)
                DailySpend(date: entry.key, amountRp: entry.value),
            ],
            cycleStart: cycleStart,
            nextAllowance: nextAllowance,
            now: now,
          ),
        );
      },
    ),
  );
});
