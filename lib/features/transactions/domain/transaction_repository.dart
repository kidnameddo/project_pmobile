import 'package:kasku/features/transactions/domain/transaction.dart';

abstract interface class TransactionRepository {
  Stream<List<Transaction>> watchAll();

  Future<void> add(Transaction transaction);

  Future<void> update(Transaction transaction);

  Future<void> delete(String id);

  Future<void> deleteAll();
}
