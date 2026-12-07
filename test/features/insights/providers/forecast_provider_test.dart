import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/features/transactions/data/in_memory_settings_repository.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/ml/category.dart';

void main() {
  test(
    'provider returns insufficient with fewer than three data days',
    () async {
      final result = await _readForecast([
        _transaction(1, 1000),
        _transaction(3, 1000),
      ], allowanceRp: 100000);

      expect(result.status, ForecastStatus.insufficient);
    },
  );

  test(
    'provider returns safe when the allowance lasts longer than the cycle',
    () async {
      final result = await _readForecast([
        _transaction(1, 1000),
        _transaction(2, 1000),
        _transaction(3, 1000),
      ], allowanceRp: 1000000);

      expect(result.status, ForecastStatus.safe);
      expect(result.nextAllowance, DateTime(2027, 1, 1));
    },
  );

  test(
    'provider returns danger when funds run out well before allowance',
    () async {
      final result = await _readForecast([
        _transaction(1, 30000),
        _transaction(2, 30000),
        _transaction(3, 30000),
      ], allowanceRp: 100000);

      expect(result.status, ForecastStatus.danger);
      expect(result.isOverspent, isFalse);
    },
  );

  test('provider marks an overspent allowance explicitly', () async {
    final result = await _readForecast([
      _transaction(1, 30000),
      _transaction(2, 30000),
      _transaction(3, 30000),
    ], allowanceRp: 80000);

    expect(result.status, ForecastStatus.danger);
    expect(result.isOverspent, isTrue);
    expect(result.runOutDate, isNull);
  });
}

Future<Forecast> _readForecast(
  List<Transaction> transactions, {
  required int allowanceRp,
}) async {
  final settingsRepository = InMemorySettingsRepository();
  await settingsRepository.update(
    AppSettings(monthlyAllowanceRp: allowanceRp, cycleStartDay: 1),
  );
  final container = ProviderContainer(
    overrides: [
      transactionRepositoryProvider.overrideWith(
        (ref) => InMemoryTransactionRepository(transactions: transactions),
      ),
      settingsRepositoryProvider.overrideWith((ref) => settingsRepository),
      clockProvider.overrideWithValue(DateTime(2026, 12, 3, 14)),
    ],
  );
  final transactionSubscription = container.listen(
    transactionsProvider,
    (previous, next) {},
    fireImmediately: true,
  );
  final settingsSubscription = container.listen(
    appSettingsProvider,
    (previous, next) {},
    fireImmediately: true,
  );

  late final Forecast result;
  try {
    await container.read(transactionsProvider.future);
    await container.read(appSettingsProvider.future);
    result = container
        .read(forecastProvider)
        .when(
          data: (forecast) => forecast,
          loading: () => throw StateError('Forecast provider masih memuat.'),
          error: (error, stackTrace) =>
              Error.throwWithStackTrace(error, stackTrace),
        );
  } finally {
    transactionSubscription.close();
    settingsSubscription.close();
    container.dispose();
  }
  return result;
}

Transaction _transaction(int day, int amountRp) => Transaction(
  id: 'transaction-$day',
  amountRp: amountRp,
  note: 'Pengeluaran kampus',
  category: Category.food,
  createdAt: DateTime(2026, 12, day, 9),
);
