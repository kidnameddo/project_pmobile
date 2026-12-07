import 'package:kasku/features/entry/domain/category_learner.dart';
import 'package:kasku/features/entry/domain/entry_analyzer.dart';
import 'package:kasku/ml/amount_parser.dart';

class MlEntryAnalyzer implements EntryAnalyzer {
  const MlEntryAnalyzer(this._predictor);

  final CategoryPredictor _predictor;

  @override
  List<AnalyzedEntry> analyze(String input) => List.unmodifiable([
    for (final entry in parseEntries(input))
      _analyzeEntry(entry.amountRp, entry.text),
  ]);

  AnalyzedEntry _analyzeEntry(int amountRp, String text) {
    final prediction = _predictor.predict(text);
    return AnalyzedEntry(
      amountRp: amountRp,
      text: text,
      category: prediction.top,
      confidence: prediction.confidence,
    );
  }
}
