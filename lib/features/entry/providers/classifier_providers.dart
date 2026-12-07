import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/features/entry/data/category_learning_service.dart';
import 'package:kasku/features/entry/data/classifier_seed_loader.dart';
import 'package:kasku/features/entry/data/drift_classifier_repository.dart';
import 'package:kasku/features/entry/domain/category_learner.dart';
import 'package:kasku/features/entry/domain/classifier_repository.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';

typedef ClassifierSeedLoader = Future<List<ClassifierSeedExample>> Function();

final classifierRepositoryProvider = Provider<ClassifierRepository>(
  (ref) => DriftClassifierRepository(ref.watch(appDatabaseProvider)),
);

final classifierSeedLoaderProvider = Provider<ClassifierSeedLoader>(
  (ref) =>
      () => loadClassifierSeedExamples(),
);

final classifierSeedProvider = FutureProvider<List<ClassifierSeedExample>>(
  (ref) => ref.watch(classifierSeedLoaderProvider)(),
);

final classifierServiceProvider = FutureProvider<CategoryLearningService>((
  ref,
) async {
  final seedExamples = await ref.watch(classifierSeedProvider.future);
  return CategoryLearningService.initialize(
    repository: ref.watch(classifierRepositoryProvider),
    transactionRepository: ref.watch(transactionRepositoryProvider),
    seedExamples: seedExamples,
  );
});

final categoryLearnerProvider = FutureProvider<CategoryLearner>(
  (ref) => ref.watch(classifierServiceProvider.future),
);
