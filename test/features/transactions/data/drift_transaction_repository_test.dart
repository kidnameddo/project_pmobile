import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/features/transactions/data/database/app_database.dart';
import 'package:kasku/features/transactions/data/drift_transaction_repository.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/ml/category.dart';

void main() {
  test('persists mutations, orders rows, and emits every change', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftTransactionRepository(database.transactionDao);
    final stream = StreamIterator(repository.watchAll());
    addTearDown(stream.cancel);

    final older = Transaction(
      id: 'older',
      amountRp: 18000,
      note: 'Nasi goreng dekat kampus',
      category: Category.food,
      createdAt: DateTime(2026, 12, 1, 12),
    );
    final newer = Transaction(
      id: 'newer',
      amountRp: 8000,
      note: 'KRL ke kampus',
      category: Category.transport,
      createdAt: DateTime(2026, 12, 2, 8),
    );

    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isEmpty);

    await repository.add(older);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.map((item) => item.id).toList(), ['older']);

    await repository.add(newer);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.map((item) => item.id).toList(), ['newer', 'older']);

    final updated = newer.copyWith(
      note: 'KRL dan bus ke kampus',
      amountRp: 10000,
    );
    await repository.update(updated);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.map((item) => item.id).toList(), ['newer', 'older']);
    expect(stream.current.first.note, updated.note);

    await repository.delete(older.id);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.map((item) => item.id).toList(), ['newer']);

    await database
        .into(database.tokenCounts)
        .insert(
          TokenCountsCompanion.insert(
            token: 'geprek',
            category: 'food',
            count: 4,
          ),
        );
    await database
        .into(database.categoryCounts)
        .insert(CategoryCountsCompanion.insert(category: 'food', docs: 2));
    final settingsBefore = await database
        .select(database.appSettingsTable)
        .getSingle();
    await repository.deleteAll();
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isEmpty);
    expect(await database.select(database.tokenCounts).get(), hasLength(1));
    expect(await database.select(database.categoryCounts).get(), hasLength(1));
    expect(
      await database.select(database.appSettingsTable).getSingle(),
      settingsBefore,
    );

    await repository.add(newer);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.single.id, 'newer');
  });
}
