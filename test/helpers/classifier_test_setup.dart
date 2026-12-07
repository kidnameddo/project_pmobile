import 'dart:io';

import 'package:kasku/features/entry/data/in_memory_classifier_repository.dart';
import 'package:kasku/features/entry/data/classifier_seed_loader.dart';
import 'package:kasku/features/entry/domain/classifier_repository.dart';
import 'package:kasku/ml/naive_bayes_classifier.dart';

class SeededClassifierTestSetup {
  const SeededClassifierTestSetup({
    required this.repository,
    required this.seedExamples,
  });

  final InMemoryClassifierRepository repository;
  final List<ClassifierSeedExample> seedExamples;
}

List<ClassifierSeedExample> readClassifierSeedExamples() =>
    parseClassifierSeedExamples(
      File('assets/seed/category_seed.json').readAsStringSync(),
    );

Future<SeededClassifierTestSetup> createSeededClassifierTestSetup() async {
  final seedExamples = readClassifierSeedExamples();
  final classifier = NaiveBayesClassifier();
  final deltas = [
    for (final example in seedExamples)
      classifier.learn(example.text, example.category),
  ];
  final repository = InMemoryClassifierRepository();
  await repository.applyDeltas(deltas);
  return SeededClassifierTestSetup(
    repository: repository,
    seedExamples: seedExamples,
  );
}
