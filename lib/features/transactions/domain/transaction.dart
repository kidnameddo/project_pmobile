import 'package:kasku/ml/category.dart';

enum TransactionSource { typed, ocr }

class Transaction {
  const Transaction({
    required this.id,
    required this.amountRp,
    required this.note,
    required this.category,
    required this.createdAt,
    this.source = TransactionSource.typed,
  });

  final String id;
  final int amountRp;
  final String note;
  final Category category;
  final DateTime createdAt;
  final TransactionSource source;

  Transaction copyWith({
    int? amountRp,
    String? note,
    Category? category,
    DateTime? createdAt,
    TransactionSource? source,
  }) => Transaction(
    id: id,
    amountRp: amountRp ?? this.amountRp,
    note: note ?? this.note,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
    source: source ?? this.source,
  );
}
