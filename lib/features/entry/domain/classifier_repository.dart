import 'package:kasku/ml/category.dart';
import 'package:kasku/ml/naive_bayes_classifier.dart';

class ClassifierCounts {
  ClassifierCounts({
    Map<Category, Map<String, int>> tokenCounts = const {},
    Map<Category, int> docCounts = const {},
  }) : tokenCounts = Map.unmodifiable({
         for (final entry in tokenCounts.entries)
           entry.key: Map<String, int>.unmodifiable(entry.value),
       }),
       docCounts = Map.unmodifiable(docCounts);

  final Map<Category, Map<String, int>> tokenCounts;
  final Map<Category, int> docCounts;

  bool get isEmpty => tokenCounts.values.every((counts) => counts.isEmpty);
}

class ClassifierSeedExample {
  const ClassifierSeedExample({required this.text, required this.category});

  final String text;
  final Category category;
}

abstract interface class ClassifierRepository {
  Future<ClassifierCounts> loadCounts();

  Future<void> applyDeltas(List<LearningDelta> deltas);

  Future<void> clear();
}
