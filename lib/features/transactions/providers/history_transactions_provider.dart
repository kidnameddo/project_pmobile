import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/providers/history_filter_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';

final historyTransactionsProvider = Provider<AsyncValue<List<Transaction>>>((
  ref,
) {
  final transactions = ref.watch(transactionsProvider);
  final filter = ref.watch(historyFilterProvider);
  final month = filter.month;
  final query = filter.query.trim().toLowerCase();

  return transactions.whenData(
    (items) => List.unmodifiable(
      items.where((item) {
        if (filter.category != null && item.category != filter.category) {
          return false;
        }
        if (month != null &&
            (item.createdAt.year != month.year ||
                item.createdAt.month != month.month)) {
          return false;
        }
        return query.isEmpty || item.note.toLowerCase().contains(query);
      }),
    ),
  );
});
