import 'package:kasku/features/entry/domain/category_learner.dart';
import 'package:kasku/features/entry/domain/classifier_repository.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/domain/transaction_repository.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/ml/naive_bayes_classifier.dart';

class CategoryLearningService implements CategoryLearner, CategoryPredictor {
  CategoryLearningService._({
    required this._repository,
    required this._transactionRepository,
    required this._seedExamples,
    required this._classifier,
  });

  final ClassifierRepository _repository;
  final TransactionRepository _transactionRepository;
  final List<ClassifierSeedExample> _seedExamples;
  NaiveBayesClassifier _classifier;
  Future<void> _pendingWrite = Future<void>.value();

  static Future<CategoryLearningService> initialize({
    required ClassifierRepository repository,
    required TransactionRepository transactionRepository,
    required List<ClassifierSeedExample> seedExamples,
  }) async {
    final counts = await repository.loadCounts();
    if (!counts.isEmpty) {
      return CategoryLearningService._(
        repository: repository,
        transactionRepository: transactionRepository,
        seedExamples: seedExamples,
        classifier: NaiveBayesClassifier(
          tokenCounts: counts.tokenCounts,
          docCounts: counts.docCounts,
        ),
      );
    }

    final classifier = NaiveBayesClassifier();
    final seedDeltas = _trainSeed(classifier, seedExamples);
    await repository.applyDeltas(seedDeltas);
    return CategoryLearningService._(
      repository: repository,
      transactionRepository: transactionRepository,
      seedExamples: seedExamples,
      classifier: classifier,
    );
  }

  @override
  Prediction predict(String text) => _classifier.predict(text);

  @override
  Future<void> learn(String text, Category category, {int weight = 1}) =>
      _enqueue(() async {
        final delta = _classifier.learn(text, category, weight: weight);
        await _repository.applyDeltas([delta]);
      });

  @override
  Future<void> updateTransactionCategory(
    Transaction transaction,
    Category category,
  ) {
    if (transaction.category == category) return Future.value();
    return _enqueue(() async {
      await _transactionRepository.update(
        transaction.copyWith(category: category),
      );
      if (transaction.note.trim().isEmpty) return;
      final delta = _classifier.learn(transaction.note, category, weight: 3);
      await _repository.applyDeltas([delta]);
    });
  }

  @override
  Future<void> reset() => _enqueue(() async {
    final classifier = NaiveBayesClassifier();
    final seedDeltas = _trainSeed(classifier, _seedExamples);
    await _repository.clear();
    await _repository.applyDeltas(seedDeltas);
    _classifier = classifier;
  });

  Future<void> _enqueue(Future<void> Function() operation) {
    final next = _pendingWrite.then(
      (_) => operation(),
      onError: (Object error, StackTrace stackTrace) => operation(),
    );
    _pendingWrite = next;
    return next;
  }

  static List<LearningDelta> _trainSeed(
    NaiveBayesClassifier classifier,
    List<ClassifierSeedExample> seedExamples,
  ) => [
    for (final example in seedExamples)
      classifier.learn(example.text, example.category),
  ];
}
