import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/features/entry/data/category_learning_service.dart';
import 'package:kasku/features/entry/data/drift_classifier_repository.dart';
import 'package:kasku/features/entry/data/ml_entry_analyzer.dart';
import 'package:kasku/features/transactions/data/database/app_database.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/ml/naive_bayes_classifier.dart';

import '../../../helpers/classifier_test_setup.dart';

void main() {
  test(
    'Drift repository stores additive deltas and clears model counts',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftClassifierRepository(database);
      final classifier = NaiveBayesClassifier();
      final delta = classifier.learn('geprek sambal', Category.food);

      await repository.applyDeltas([delta, delta]);
      final loaded = await repository.loadCounts();

      expect(loaded.docCounts[Category.food], 2);
      expect(loaded.tokenCounts[Category.food]!['geprek'], 2);

      final reloaded = await DriftClassifierRepository(database).loadCounts();
      expect(reloaded.docCounts, loaded.docCounts);
      expect(reloaded.tokenCounts, loaded.tokenCounts);

      await repository.clear();
      expect((await repository.loadCounts()).isEmpty, isTrue);
    },
  );

  test(
    'seed is applied only once and loaded counts preserve predictions',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftClassifierRepository(database);
      final seedExamples = readClassifierSeedExamples();
      final firstService = await CategoryLearningService.initialize(
        repository: repository,
        transactionRepository: InMemoryTransactionRepository(),
        seedExamples: seedExamples,
      );
      final originalCounts = await repository.loadCounts();
      final expected = firstService.predict('geprek sambal');

      final secondService = await CategoryLearningService.initialize(
        repository: DriftClassifierRepository(database),
        transactionRepository: InMemoryTransactionRepository(),
        seedExamples: seedExamples,
      );

      final reloadedCounts = await repository.loadCounts();
      expect(reloadedCounts.tokenCounts, originalCounts.tokenCounts);
      expect(reloadedCounts.docCounts, originalCounts.docCounts);
      final actual = secondService.predict('geprek sambal');
      expect(actual.top, expected.top);
      expect(actual.confidence, expected.confidence);
      expect(
        actual.ranked.map((prediction) => prediction.category),
        expected.ranked.map((prediction) => prediction.category),
      );
    },
  );

  test('reset restores seed counts without changing transactions', () async {
    final setup = await createSeededClassifierTestSetup();
    final transactions = InMemoryTransactionRepository();
    final service = await CategoryLearningService.initialize(
      repository: setup.repository,
      transactionRepository: transactions,
      seedExamples: setup.seedExamples,
    );
    final seedCounts = await setup.repository.loadCounts();
    await service.learn('geprek sambal', Category.transport, weight: 3);

    final transaction = Transaction(
      id: 'existing',
      amountRp: 18000,
      note: 'geprek sambal',
      category: Category.food,
      createdAt: DateTime(2026),
    );
    await transactions.add(transaction);
    await service.reset();

    final resetCounts = await setup.repository.loadCounts();
    expect(resetCounts.tokenCounts, seedCounts.tokenCounts);
    expect(resetCounts.docCounts, seedCounts.docCounts);
    expect(await transactions.watchAll().first, [transaction]);
    expect(service.predict('geprek sambal').top, Category.food);
  });

  test(
    'category update learns with weight three and same category does not',
    () async {
      final setup = await createSeededClassifierTestSetup();
      final transactions = InMemoryTransactionRepository();
      final service = await CategoryLearningService.initialize(
        repository: setup.repository,
        transactionRepository: transactions,
        seedExamples: setup.seedExamples,
      );
      final transaction = Transaction(
        id: 'existing',
        amountRp: 18000,
        note: 'geprek sambal',
        category: Category.food,
        createdAt: DateTime(2026),
      );
      await transactions.add(transaction);
      final before = await setup.repository.loadCounts();

      await service.updateTransactionCategory(transaction, Category.food);
      final unchanged = await setup.repository.loadCounts();
      expect(unchanged.tokenCounts, before.tokenCounts);
      expect(unchanged.docCounts, before.docCounts);

      await service.updateTransactionCategory(transaction, Category.transport);
      final after = await setup.repository.loadCounts();
      expect(
        after.docCounts[Category.transport],
        before.docCounts[Category.transport]! + 3,
      );
      expect(
        after.tokenCounts[Category.transport]!['geprek'],
        (before.tokenCounts[Category.transport]?['geprek'] ?? 0) + 3,
      );
      expect(
        (await transactions.watchAll().first).single.category,
        Category.transport,
      );
    },
  );

  test('ML analyzer parses entries and reports uncertain text', () async {
    final setup = await createSeededClassifierTestSetup();
    final service = await CategoryLearningService.initialize(
      repository: setup.repository,
      transactionRepository: InMemoryTransactionRepository(),
      seedExamples: setup.seedExamples,
    );
    final analyzer = MlEntryAnalyzer(service);

    final single = analyzer.analyze('geprek 18rb');
    expect(single, hasLength(1));
    expect(single.single.amountRp, 18000);
    expect(single.single.text, 'geprek');
    expect(single.single.category, Category.food);

    expect(analyzer.analyze('geprek 15rb + es teh 5rb'), hasLength(2));
    expect(analyzer.analyze('geprek'), isEmpty);
    expect(analyzer.analyze('xyzquv 18rb').single.confidence, lessThan(0.6));
  });
}
