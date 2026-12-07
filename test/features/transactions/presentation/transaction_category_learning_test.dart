import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/data/in_memory_classifier_repository.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/domain/transaction_repository.dart';
import 'package:kasku/features/transactions/presentation/transaction_details_content.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/theme/app_theme.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/ui/widgets/skeleton/panel_skeleton.dart';

import '../../../helpers/pump_app.dart';

import '../../../helpers/classifier_test_setup.dart';

void main() {
  for (final size in [const Size(360, 800), const Size(1280, 800)]) {
    testWidgets('category change learns after update at ${size.width}px', (
      tester,
    ) async {
      final app = await _pumpDetails(
        tester,
        size,
        operationDuration: const Duration(milliseconds: 300),
      );
      final before = await app.classifierRepository.loadCounts();

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TRANSPORT').last);
      await tester.pump();
      expect(find.byType(PanelSkeleton), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      final after = await app.classifierRepository.loadCounts();
      expect(
        app.transactionRepository.transactions.single.category,
        Category.transport,
      );
      expect(
        after.docCounts[Category.transport],
        before.docCounts[Category.transport]! + 3,
      );
      expect(
        after.tokenCounts[Category.transport]!['geprek'],
        (before.tokenCounts[Category.transport]?['geprek'] ?? 0) + 3,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('selecting same category does not learn at ${size.width}px', (
      tester,
    ) async {
      final app = await _pumpDetails(tester, size);
      final before = await app.classifierRepository.loadCounts();

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('MAKAN').last);
      await tester.pumpAndSettle();

      final after = await app.classifierRepository.loadCounts();
      expect(after.tokenCounts, before.tokenCounts);
      expect(after.docCounts, before.docCounts);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<_DetailsTestApp> _pumpDetails(
  WidgetTester tester,
  Size size, {
  Duration operationDuration = Duration.zero,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final setup = await createSeededClassifierTestSetup();
  final transaction = Transaction(
    id: 'existing',
    amountRp: 18000,
    note: 'geprek sambal',
    category: Category.food,
    createdAt: DateTime(2026, 12, 1),
  );
  final transactionRepository = _TestTransactionRepository(transaction);
  await pumpApp(
    tester,
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TransactionDetailsContent(
            transaction: transaction,
            onDelete: () => transactionRepository.delete(transaction.id),
          ),
        ),
      ),
    ),
    timing: SkeletonTiming(boot: Duration.zero, operation: operationDuration),
    containerFactory: (timing) => ProviderContainer(
      overrides: [
        skeletonTimingProvider.overrideWithValue(timing),
        transactionRepositoryProvider.overrideWith(
          (ref) => transactionRepository,
        ),
        classifierRepositoryProvider.overrideWith((ref) => setup.repository),
        classifierSeedLoaderProvider.overrideWith(
          (ref) =>
              () async => setup.seedExamples,
        ),
      ],
    ),
  );
  await tester.pumpAndSettle();
  return _DetailsTestApp(setup.repository, transactionRepository);
}

class _DetailsTestApp {
  const _DetailsTestApp(this.classifierRepository, this.transactionRepository);

  final InMemoryClassifierRepository classifierRepository;
  final _TestTransactionRepository transactionRepository;
}

class _TestTransactionRepository implements TransactionRepository {
  _TestTransactionRepository(Transaction transaction)
    : transactions = [transaction];

  final List<Transaction> transactions;

  @override
  Stream<List<Transaction>> watchAll() =>
      Stream.value(List.unmodifiable(transactions));

  @override
  Future<void> add(Transaction transaction) async {
    transactions.add(transaction);
  }

  @override
  Future<void> update(Transaction transaction) async {
    final index = transactions.indexWhere((item) => item.id == transaction.id);
    if (index < 0) throw StateError('Transaction not found');
    transactions[index] = transaction;
  }

  @override
  Future<void> delete(String id) async {
    transactions.removeWhere((transaction) => transaction.id == id);
  }

  @override
  Future<void> deleteAll() async => transactions.clear();
}
