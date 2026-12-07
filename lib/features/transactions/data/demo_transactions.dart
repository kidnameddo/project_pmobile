import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/ml/category.dart';

abstract final class DemoTransactions {
  static const assetPath = 'test/fixtures/demo_transactions.json';

  static Future<List<Transaction>> load({
    required DateTime now,
    AssetBundle? bundle,
  }) async =>
      parse(await (bundle ?? rootBundle).loadString(assetPath), now: now);

  static List<Transaction> parse(String contents, {required DateTime now}) {
    final decoded = jsonDecode(contents);
    if (decoded is! List<Object?>) {
      throw const FormatException('Data transaksi contoh harus berupa list.');
    }

    final today = DateTime(now.year, now.month, now.day);
    return List.unmodifiable([
      for (var index = 0; index < decoded.length; index++)
        _parseTransaction(decoded[index], index, today),
    ]);
  }

  static Transaction _parseTransaction(
    Object? value,
    int index,
    DateTime today,
  ) {
    if (value is! Map<String, Object?>) {
      throw const FormatException('Format transaksi contoh tidak valid.');
    }
    final categoryName = value['category'];
    final amountRp = value['amountRp'];
    final note = value['note'];
    final daysAgo = value['daysAgo'];
    if (categoryName is! String ||
        amountRp is! int ||
        note is! String ||
        daysAgo is! int) {
      throw const FormatException('Data transaksi contoh tidak lengkap.');
    }

    return Transaction(
      id: 'demo-${(index + 1).toString().padLeft(3, '0')}',
      amountRp: amountRp,
      note: note,
      category: Category.values.byName(categoryName),
      createdAt: today
          .subtract(Duration(days: daysAgo))
          .add(Duration(hours: 7 + (index % 12), minutes: (index * 7) % 60)),
    );
  }
}
