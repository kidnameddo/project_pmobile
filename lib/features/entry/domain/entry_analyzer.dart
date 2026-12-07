import 'package:kasku/ml/category.dart';

class AnalyzedEntry {
  const AnalyzedEntry({
    required this.amountRp,
    required this.text,
    required this.category,
    required this.confidence,
  });

  final int amountRp;
  final String text;
  final Category category;
  final double confidence;

  AnalyzedEntry copyWith({int? amountRp, String? text, Category? category}) =>
      AnalyzedEntry(
        amountRp: amountRp ?? this.amountRp,
        text: text ?? this.text,
        category: category ?? this.category,
        confidence: confidence,
      );
}

abstract interface class EntryAnalyzer {
  List<AnalyzedEntry> analyze(String input);
}
