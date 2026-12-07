import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/ml/category.dart';

class HistoryFilter {
  const HistoryFilter({this.category, this.month, this.query = ''});

  final Category? category;
  final DateTime? month;
  final String query;

  HistoryFilter copyWith({
    Category? category,
    DateTime? month,
    String? query,
    bool clearCategory = false,
    bool clearMonth = false,
  }) => HistoryFilter(
    category: clearCategory ? null : category ?? this.category,
    month: clearMonth ? null : month ?? this.month,
    query: query ?? this.query,
  );
}

final historyFilterProvider =
    NotifierProvider<HistoryFilterNotifier, HistoryFilter>(
      HistoryFilterNotifier.new,
    );

class HistoryFilterNotifier extends Notifier<HistoryFilter> {
  @override
  HistoryFilter build() => const HistoryFilter();

  void setCategory(Category? category) {
    state = state.copyWith(category: category, clearCategory: category == null);
  }

  void setMonth(DateTime? month) {
    state = state.copyWith(month: month, clearMonth: month == null);
  }

  void setQuery(String query) => state = state.copyWith(query: query);

  void clear() => state = const HistoryFilter();
}
