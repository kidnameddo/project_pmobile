import 'package:drift/drift.dart';
import 'package:kasku/features/transactions/data/database/app_database.dart';
import 'package:kasku/features/transactions/domain/transaction.dart' as domain;
import 'package:kasku/features/transactions/domain/transaction_repository.dart';
import 'package:kasku/ml/category.dart';

class DriftTransactionRepository implements TransactionRepository {
  const DriftTransactionRepository(this._dao);

  final TransactionDao _dao;

  @override
  Stream<List<domain.Transaction>> watchAll() =>
      _dao.watchAll().map((rows) => List.unmodifiable(rows.map(_toDomain)));

  @override
  Future<void> add(domain.Transaction transaction) async {
    await _dao.insert(_toCompanion(transaction));
  }

  @override
  Future<void> update(domain.Transaction transaction) async {
    final changed = await _dao.updateById(
      _toCompanion(transaction),
      transaction.id,
    );
    if (changed == 0) {
      throw StateError('Transaksi ${transaction.id} tidak ditemukan.');
    }
  }

  @override
  Future<void> delete(String id) async {
    final changed = await _dao.deleteById(id);
    if (changed == 0) {
      throw StateError('Transaksi $id tidak ditemukan.');
    }
  }

  @override
  Future<void> deleteAll() async {
    await _dao.deleteAll();
  }

  domain.Transaction _toDomain(TransactionRow row) => domain.Transaction(
    id: row.id,
    amountRp: row.amountRp,
    note: row.note,
    category: Category.values.byName(row.category),
    createdAt: row.createdAt,
    source: domain.TransactionSource.values.byName(row.source),
  );

  TransactionsCompanion _toCompanion(domain.Transaction transaction) =>
      TransactionsCompanion.insert(
        id: transaction.id,
        amountRp: transaction.amountRp,
        note: transaction.note,
        category: transaction.category.name,
        createdAt: transaction.createdAt,
        source: Value(transaction.source.name),
      );
}
