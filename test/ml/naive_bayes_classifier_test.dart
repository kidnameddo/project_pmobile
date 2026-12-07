import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/ml/naive_bayes_classifier.dart';

const _seedPath = 'assets/seed/category_seed.json';
const _holdoutPath = 'test/fixtures/category_holdout.json';

void main() {
  test('returns normalized probabilities for all categories', () {
    final classifier = NaiveBayesClassifier()
      ..learn('nasi geprek', Category.food)
      ..learn('naik bus', Category.transport);

    final prediction = classifier.predict('nasi geprek');
    expect(prediction.ranked, hasLength(Category.values.length));
    expect(
      prediction.ranked.map((result) => result.category).toSet(),
      Category.values.toSet(),
    );
    expect(
      prediction.ranked.fold<double>(
        0,
        (total, result) => total + result.probability,
      ),
      closeTo(1, 1e-12),
    );
    expect(prediction.top, Category.food);
    expect(prediction.confidence, prediction.ranked.first.probability);
  });

  test('constructor copies supplied count maps', () {
    final sourceCounts = <Category, Map<String, int>>{
      Category.food: {'nasi': 2},
    };
    final sourceDocs = <Category, int>{Category.food: 1};
    final classifier = NaiveBayesClassifier(
      tokenCounts: sourceCounts,
      docCounts: sourceDocs,
    );

    sourceCounts[Category.food]!['nasi'] = 20;
    sourceDocs[Category.food] = 10;

    expect(classifier.tokenCounts[Category.food]?['nasi'], 2);
    expect(classifier.docCounts[Category.food], 1);
  });

  test('ignores unseen features and uses priors for unknown text', () {
    final classifier = NaiveBayesClassifier()
      ..learn('makan geprek', Category.food)
      ..learn('naik bus', Category.transport);

    final priorPrediction = classifier.predict('kataasinglain');
    final mixedPrediction = classifier.predict('kataasinglain lainnya');
    expect(
      mixedPrediction.ranked.map((result) => result.probability),
      priorPrediction.ranked.map((result) => result.probability),
    );
  });

  test('learning moves predictions toward the corrected category', () {
    final classifier = NaiveBayesClassifier()
      ..learn('nasi geprek', Category.food)
      ..learn('naik bus kampus', Category.transport)
      ..learn('beli buku', Category.education);
    final before = classifier.predict('nasi geprek');

    classifier.learn('nasi geprek', Category.transport, weight: 3);
    final after = classifier.predict('nasi geprek');

    expect(after.top, Category.transport);
    expect(after.ranked.first.probability, greaterThan(before.confidence));
  });

  test('weight three has a stronger correction effect than weight one', () {
    final one = _correctionClassifier()
      ..learn('nasi geprek', Category.transport, weight: 1);
    final three = _correctionClassifier()
      ..learn('nasi geprek', Category.transport, weight: 3);

    expect(
      three.predict('nasi geprek').ranked.first.probability,
      greaterThan(one.predict('nasi geprek').ranked.first.probability),
    );
  });

  test('learning delta matches weighted snapshot count changes', () {
    final classifier = NaiveBayesClassifier();
    final delta = classifier.learn('makan makan', Category.food, weight: 3);

    expect(delta.category, Category.food);
    expect(delta.additionalDocs, 3);
    expect(delta.additionalFeatureCounts, {'makan': 6, 'makan makan': 3});
    expect(classifier.docCounts[Category.food], 3);
    expect(
      classifier.tokenCounts[Category.food],
      delta.additionalFeatureCounts,
    );
  });

  test('restoring count snapshots preserves predictions and copies input', () {
    final source = NaiveBayesClassifier()
      ..learn('nasi geprek', Category.food)
      ..learn('naik bus', Category.transport)
      ..learn('bayar kos bulanan', Category.housing);
    final counts = source.tokenCounts;
    final docs = source.docCounts;
    final restored = NaiveBayesClassifier(tokenCounts: counts, docCounts: docs);

    for (final text in ['nasi geprek', 'naik bus', 'bayar kos']) {
      expect(
        restored.predict(text).ranked.map((result) => result.probability),
        source.predict(text).ranked.map((result) => result.probability),
      );
    }
    expect(() => counts[Category.food]!.clear(), throwsUnsupportedError);
  });

  test('rejects invalid learning weights', () {
    expect(
      () => NaiveBayesClassifier().learn('kopi', Category.food, weight: 0),
      throwsArgumentError,
    );
  });

  test('seed and holdout datasets are valid and disjoint', () {
    final seed = _readRows(_seedPath);
    final holdout = _readRows(_holdoutPath);
    final seedTexts = seed.map((row) => row['text']! as String).toSet();
    final holdoutTexts = holdout.map((row) => row['text']! as String).toSet();
    final categoryCounts = {
      for (final category in Category.values) category: 0,
    };
    final holdoutCategoryCounts = {
      for (final category in Category.values) category: 0,
    };

    expect(seedTexts, hasLength(seed.length));
    for (final row in seed) {
      final categoryName = row['category']! as String;
      final category = Category.values.byName(categoryName);
      categoryCounts.update(category, (count) => count + 1);
    }
    expect(categoryCounts.values, everyElement(greaterThanOrEqualTo(30)));
    for (final row in holdout) {
      final category = Category.values.byName(row['category']! as String);
      holdoutCategoryCounts.update(category, (count) => count + 1);
    }
    expect(holdoutTexts, hasLength(holdout.length));
    expect(holdoutCategoryCounts.values, everyElement(greaterThanOrEqualTo(6)));
    expect(holdout.every((row) => !seedTexts.contains(row['text'])), isTrue);
    expect(holdout, hasLength(greaterThanOrEqualTo(48)));
  });

  final holdoutScore = _scoreHoldout();
  test(
    'seeded classifier reaches holdout accuracy '
    '${holdoutScore.$1}/${holdoutScore.$2} '
    '(${(holdoutScore.$1 * 100 / holdoutScore.$2).toStringAsFixed(1)}%)',
    () => expect(holdoutScore.$1 / holdoutScore.$2, greaterThanOrEqualTo(0.8)),
  );
}

NaiveBayesClassifier _correctionClassifier() => NaiveBayesClassifier()
  ..learn('nasi geprek', Category.food)
  ..learn('naik bus kampus', Category.transport)
  ..learn('beli buku', Category.education);

NaiveBayesClassifier _seededClassifier() {
  final classifier = NaiveBayesClassifier();
  for (final row in _readRows(_seedPath)) {
    classifier.learn(
      row['text']! as String,
      Category.values.byName(row['category']! as String),
    );
  }
  return classifier;
}

(int, int) _scoreHoldout() {
  final classifier = _seededClassifier();
  final holdout = _readRows(_holdoutPath);
  var correct = 0;
  for (final row in holdout) {
    final expected = Category.values.byName(row['category']! as String);
    if (classifier.predict(row['text']! as String).top == expected) {
      correct++;
    }
  }
  return (correct, holdout.length);
}

List<Map<String, Object?>> _readRows(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as List<Object?>)
        .cast<Map<String, Object?>>();
