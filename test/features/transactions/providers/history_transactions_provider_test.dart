import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/transactions/providers/history_filter_provider.dart';
import 'package:kasku/features/transactions/providers/history_transactions_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ml/category.dart';

import '../../../fixtures/demo_transactions.dart';

void main() {
  test('history provider filters by category and note text', () async {
    final demoTransactions = await loadDemoTransactions(
      now: DateTime(2026, 12, 3),
    );
    final container = ProviderContainer(
      overrides: [
        transactionRepositoryProvider.overrideWith(
          (ref) =>
              InMemoryTransactionRepository(transactions: demoTransactions),
        ),
      ],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(
      transactionsProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    final all = await container.read(transactionsProvider.future);
    container.read(historyFilterProvider.notifier).setCategory(Category.food);
    container.read(historyFilterProvider.notifier).setQuery('geprek');

    final filtered = container.read(historyTransactionsProvider).asData!.value;
    expect(filtered, isNotEmpty);
    expect(filtered.length, lessThan(all.length));
    expect(filtered.every((item) => item.category == Category.food), isTrue);
    expect(
      filtered.every((item) => item.note.toLowerCase().contains('geprek')),
      isTrue,
    );
  });
}
