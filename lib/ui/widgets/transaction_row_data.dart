class TransactionRowData {
  const TransactionRowData({
    required this.id,
    required this.date,
    required this.note,
    required this.category,
    required this.amountRp,
  });

  final String id;
  final String date;
  final String note;
  final String category;
  final int amountRp;
}
