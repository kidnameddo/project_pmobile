import 'package:kasku/core/date_utils.dart';
import 'package:kasku/features/transactions/presentation/history_filter_bar.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/ml/category.dart';

List<HistoryMonthOption> buildHistoryMonthOptions(
  List<Transaction> transactions,
) {
  final values = <String, DateTime>{};
  for (final transaction in transactions) {
    final date = transaction.createdAt;
    final month = DateTime(date.year, date.month);
    values['${date.year}-${date.month.toString().padLeft(2, '0')}'] = month;
  }
  final entries = values.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return [
    for (final entry in entries)
      HistoryMonthOption(value: entry.key, label: formatMonth(entry.value)),
  ];
}

String historyMonthLabel(DateTime? selected, List<HistoryMonthOption> options) {
  if (selected == null) return 'SEMUA BULAN';
  for (final option in options) {
    final month = _parseMonthKey(option.value);
    if (month.year == selected.year && month.month == selected.month) {
      return option.label;
    }
  }
  return 'SEMUA BULAN';
}

DateTime? historyMonthFromLabel(
  String label,
  List<HistoryMonthOption> options,
) {
  if (label == 'SEMUA BULAN') return null;
  for (final option in options) {
    if (option.label == label) return _parseMonthKey(option.value);
  }
  return null;
}

Category? categoryFromHistoryLabel(String label) {
  for (final category in Category.values) {
    if (category.label == label) return category;
  }
  return null;
}

DateTime _parseMonthKey(String value) {
  final parts = value.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]));
}
