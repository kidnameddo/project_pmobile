import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/features/transactions/data/database/app_database.dart';
import 'package:kasku/features/transactions/data/drift_transaction_repository.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/domain/transaction_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) =>
      DriftTransactionRepository(ref.watch(appDatabaseProvider).transactionDao),
);

final transactionsProvider = StreamProvider<List<Transaction>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAll(),
);

final selectedTransactionIdProvider =
    NotifierProvider<SelectedTransactionIdNotifier, String?>(
      SelectedTransactionIdNotifier.new,
    );

class SelectedTransactionIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}
