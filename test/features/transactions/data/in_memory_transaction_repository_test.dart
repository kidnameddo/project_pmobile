import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/ml/category.dart';

import '../../../fixtures/demo_transactions.dart';

void main() {
  test('adds, updates, and permanently deletes transactions', () async {
    final demoTransactions = await loadDemoTransactions(
      now: DateTime(2026, 12, 3),
    );
    final repository = InMemoryTransactionRepository(
      transactions: demoTransactions,
    );
    final transaction = Transaction(
      id: 'test-transaction',
      amountRp: 18000,
      note: 'Nasi goreng dekat kampus',
      category: Category.food,
      createdAt: DateTime(2026, 12, 2, 12),
    );
    final initialTransactions = await repository.watchAll().first;

    await repository.add(transaction);
    var transactions = await repository.watchAll().first;
    expect(transactions, hasLength(initialTransactions.length + 1));
    expect(transactions.any((item) => item.id == transaction.id), isTrue);

    final updated = transaction.copyWith(
      note: 'Nasi goreng dan es teh',
      category: Category.shopping,
    );
    await repository.update(updated);
    transactions = await repository.watchAll().first;
    expect(
      transactions.firstWhere((item) => item.id == transaction.id).note,
      updated.note,
    );

    await repository.delete(transaction.id);
    transactions = await repository.watchAll().first;
    expect(transactions.any((item) => item.id == transaction.id), isFalse);
  });

  test('deleteAll emits empty history and allows later inserts', () async {
    final transaction = Transaction(
      id: 'bulk-delete',
      amountRp: 18000,
      note: 'ayam geprek',
      category: Category.food,
      createdAt: DateTime(2026, 12, 4),
    );
    final repository = InMemoryTransactionRepository(
      transactions: [transaction],
    );
    final stream = StreamIterator(repository.watchAll());
    addTearDown(stream.cancel);

    expect(await stream.moveNext(), isTrue);
    expect(stream.current, hasLength(1));
    await repository.deleteAll();
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isEmpty);

    await repository.add(
      Transaction(
        id: 'after-delete',
        amountRp: transaction.amountRp,
        note: transaction.note,
        category: transaction.category,
        createdAt: transaction.createdAt,
      ),
    );
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.single.id, 'after-delete');
  });
}
