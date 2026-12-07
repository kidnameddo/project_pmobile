import 'dart:async';

import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/domain/transaction_repository.dart';

class InMemoryTransactionRepository implements TransactionRepository {
  InMemoryTransactionRepository({List<Transaction> transactions = const []})
    : _transactions = List.of(transactions);

  final List<Transaction> _transactions;
  final StreamController<List<Transaction>> _changes =
      StreamController<List<Transaction>>.broadcast(sync: true);

  @override
  Stream<List<Transaction>> watchAll() => Stream.multi((controller) {
    controller.add(_snapshot());
    final subscription = _changes.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.onCancel = subscription.cancel;
  });

  @override
  Future<void> add(Transaction transaction) async {
    if (_transactions.any((item) => item.id == transaction.id)) {
      throw StateError('Transaksi dengan id ${transaction.id} sudah ada.');
    }
    _transactions.add(transaction);
    _emit();
  }

  @override
  Future<void> update(Transaction transaction) async {
    final index = _transactions.indexWhere((item) => item.id == transaction.id);
    if (index < 0) {
      throw StateError('Transaksi ${transaction.id} tidak ditemukan.');
    }
    _transactions[index] = transaction;
    _emit();
  }

  @override
  Future<void> delete(String id) async {
    final index = _transactions.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw StateError('Transaksi $id tidak ditemukan.');
    }
    _transactions.removeAt(index);
    _emit();
  }

  @override
  Future<void> deleteAll() async {
    if (_transactions.isEmpty) return;
    _transactions.clear();
    _emit();
  }

  List<Transaction> _snapshot() {
    final result = List<Transaction>.of(_transactions)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(result);
  }

  void _emit() => _changes.add(_snapshot());
}
