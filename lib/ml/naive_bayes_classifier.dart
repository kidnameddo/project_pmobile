import 'dart:math' as math;

import 'category.dart';
import 'text_normalizer.dart';

const double laplaceAlpha = 1;
const double needsConfirmationThreshold = 0.6;

class NaiveBayesClassifier {
  NaiveBayesClassifier({
    Map<Category, Map<String, int>> tokenCounts = const {},
    Map<Category, int> docCounts = const {},
  }) : _tokenCounts = {
         for (final category in Category.values)
           category: Map.of(tokenCounts[category] ?? const {}),
       },
       _docCounts = {
         for (final category in Category.values)
           category: docCounts[category] ?? 0,
       } {
    for (final categoryCounts in _tokenCounts.values) {
      if (categoryCounts.values.any((count) => count < 0)) {
        throw ArgumentError.value(tokenCounts, 'tokenCounts');
      }
    }
    if (_docCounts.values.any((count) => count < 0)) {
      throw ArgumentError.value(docCounts, 'docCounts');
    }
  }

  final Map<Category, Map<String, int>> _tokenCounts;
  final Map<Category, int> _docCounts;

  Map<Category, Map<String, int>> get tokenCounts => Map.unmodifiable({
    for (final entry in _tokenCounts.entries)
      entry.key: Map<String, int>.unmodifiable(entry.value),
  });

  Map<Category, int> get docCounts => Map.unmodifiable(_docCounts);

  int get vocabularySize => {
    for (final categoryCounts in _tokenCounts.values)
      for (final entry in categoryCounts.entries)
        if (entry.value > 0) entry.key,
  }.length;

  Prediction predict(String text) {
    final features = extractFeatures(normalizeText(text));
    final knownFeatures = features
        .where(
          (feature) => _tokenCounts.values.any(
            (categoryCounts) => (categoryCounts[feature] ?? 0) > 0,
          ),
        )
        .toList(growable: false);
    final totalDocuments = _docCounts.values.fold<int>(
      0,
      (total, count) => total + count,
    );
    final vocabulary = vocabularySize;
    final logScores = <Category, double>{};

    for (final category in Category.values) {
      final documents = _docCounts[category] ?? 0;
      var score = math.log(
        (documents + laplaceAlpha) /
            (totalDocuments + Category.values.length * laplaceAlpha),
      );
      if (knownFeatures.isNotEmpty && vocabulary > 0) {
        final categoryCounts = _tokenCounts[category] ?? const {};
        final totalFeatures = categoryCounts.values.fold<int>(
          0,
          (total, count) => total + count,
        );
        for (final feature in knownFeatures) {
          score += math.log(
            ((categoryCounts[feature] ?? 0) + laplaceAlpha) /
                (totalFeatures + vocabulary * laplaceAlpha),
          );
        }
      }
      logScores[category] = score;
    }

    final maximumLogScore = logScores.values.reduce(math.max);
    final normalization = logScores.values.fold<double>(
      0,
      (total, score) => total + math.exp(score - maximumLogScore),
    );
    final ranked =
        [
          for (final category in Category.values)
            CategoryPrediction(
              category: category,
              probability:
                  math.exp(logScores[category]! - maximumLogScore) /
                  normalization,
            ),
        ]..sort((first, second) {
          final probabilityOrder = second.probability.compareTo(
            first.probability,
          );
          return probabilityOrder != 0
              ? probabilityOrder
              : first.category.index.compareTo(second.category.index);
        });

    final topPrediction = ranked.first;
    return Prediction(
      ranked: List.unmodifiable(ranked),
      top: topPrediction.category,
      confidence: topPrediction.probability,
      needsConfirmation: topPrediction.probability < needsConfirmationThreshold,
    );
  }

  LearningDelta learn(String text, Category category, {int weight = 1}) {
    if (weight < 1) throw ArgumentError.value(weight, 'weight');

    final features = extractFeatures(normalizeText(text));
    final addedCounts = <String, int>{};
    for (final feature in features) {
      addedCounts.update(
        feature,
        (count) => count + weight,
        ifAbsent: () => weight,
      );
      _tokenCounts[category]!.update(
        feature,
        (count) => count + weight,
        ifAbsent: () => weight,
      );
    }
    _docCounts.update(category, (count) => count + weight);

    return LearningDelta(
      category: category,
      additionalDocs: weight,
      additionalFeatureCounts: Map.unmodifiable(addedCounts),
    );
  }
}

class CategoryPrediction {
  const CategoryPrediction({required this.category, required this.probability});

  final Category category;
  final double probability;
}

class Prediction {
  const Prediction({
    required this.ranked,
    required this.top,
    required this.confidence,
    required this.needsConfirmation,
  });

  final List<CategoryPrediction> ranked;
  final Category top;
  final double confidence;
  final bool needsConfirmation;
}

class LearningDelta {
  const LearningDelta({
    required this.category,
    required this.additionalDocs,
    required this.additionalFeatureCounts,
  });

  final Category category;
  final int additionalDocs;
  final Map<String, int> additionalFeatureCounts;
}
