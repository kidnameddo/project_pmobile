import 'package:drift/drift.dart';
import 'package:kasku/features/entry/domain/classifier_repository.dart';
import 'package:kasku/features/transactions/data/database/app_database.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/ml/naive_bayes_classifier.dart';

class DriftClassifierRepository implements ClassifierRepository {
  const DriftClassifierRepository(this._database);

  final AppDatabase _database;

  @override
  Future<ClassifierCounts> loadCounts() async {
    final tokenRows = await _database.select(_database.tokenCounts).get();
    final docRows = await _database.select(_database.categoryCounts).get();
    final tokenCounts = <Category, Map<String, int>>{};
    for (final row in tokenRows) {
      final category = Category.values.byName(row.category);
      tokenCounts.putIfAbsent(category, () => {})[row.token] = row.count;
    }
    return ClassifierCounts(
      tokenCounts: tokenCounts,
      docCounts: {
        for (final row in docRows)
          Category.values.byName(row.category): row.docs,
      },
    );
  }

  @override
  Future<void> applyDeltas(List<LearningDelta> deltas) async {
    if (deltas.isEmpty) return;

    final addedCounts = <(String, Category), int>{};
    final addedDocs = <Category, int>{};
    for (final delta in deltas) {
      addedDocs.update(
        delta.category,
        (count) => count + delta.additionalDocs,
        ifAbsent: () => delta.additionalDocs,
      );
      for (final feature in delta.additionalFeatureCounts.entries) {
        addedCounts.update(
          (feature.key, delta.category),
          (count) => count + feature.value,
          ifAbsent: () => feature.value,
        );
      }
    }

    await _database.transaction(() async {
      for (final entry in addedCounts.entries) {
        await _database.customInsert(
          'INSERT INTO token_counts (token, category, count) '
          'VALUES (?, ?, ?) ON CONFLICT(token, category) '
          'DO UPDATE SET count = count + excluded.count',
          variables: [
            Variable.withString(entry.key.$1),
            Variable.withString(entry.key.$2.name),
            Variable.withInt(entry.value),
          ],
        );
      }
      for (final entry in addedDocs.entries) {
        await _database.customInsert(
          'INSERT INTO category_counts (category, docs) VALUES (?, ?) '
          'ON CONFLICT(category) DO UPDATE SET docs = docs + excluded.docs',
          variables: [
            Variable.withString(entry.key.name),
            Variable.withInt(entry.value),
          ],
        );
      }
    });
  }

  @override
  Future<void> clear() async {
    await _database.transaction(() async {
      await _database.delete(_database.tokenCounts).go();
      await _database.delete(_database.categoryCounts).go();
    });
  }
}
