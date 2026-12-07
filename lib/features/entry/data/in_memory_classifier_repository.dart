import 'package:kasku/features/entry/domain/classifier_repository.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/ml/naive_bayes_classifier.dart';

class InMemoryClassifierRepository implements ClassifierRepository {
  ClassifierCounts _counts = ClassifierCounts();

  @override
  Future<ClassifierCounts> loadCounts() async => _counts;

  @override
  Future<void> applyDeltas(List<LearningDelta> deltas) async {
    final tokenCounts = {
      for (final entry in _counts.tokenCounts.entries)
        entry.key: Map<String, int>.of(entry.value),
    };
    final docCounts = Map<Category, int>.of(_counts.docCounts);

    for (final delta in deltas) {
      final categoryCounts = tokenCounts.putIfAbsent(delta.category, () => {});
      for (final entry in delta.additionalFeatureCounts.entries) {
        categoryCounts.update(
          entry.key,
          (count) => count + entry.value,
          ifAbsent: () => entry.value,
        );
      }
      docCounts.update(
        delta.category,
        (count) => count + delta.additionalDocs,
        ifAbsent: () => delta.additionalDocs,
      );
    }

    _counts = ClassifierCounts(tokenCounts: tokenCounts, docCounts: docCounts);
  }

  @override
  Future<void> clear() async {
    _counts = ClassifierCounts();
  }
}
