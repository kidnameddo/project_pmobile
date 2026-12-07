import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/features/entry/data/in_memory_classifier_repository.dart';
import 'package:kasku/features/entry/presentation/entry_flow.dart';
import 'package:kasku/features/entry/presentation/entry_screen.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/domain/transaction_repository.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/theme/app_theme.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/features/insights/presentation/home_skeleton.dart';
import 'package:kasku/ui/widgets/skeleton/busy_overlay.dart';

import '../../../helpers/classifier_test_setup.dart';

void main() {
  testWidgets('phone entry previews and saves a transaction without overflow', (
    tester,
  ) async {
    final app = await _pumpEntry(
      tester,
      const Size(360, 800),
      operationDuration: const Duration(milliseconds: 300),
    );
    final repository = app.repository;

    await tester.tap(find.text('BUKA CATAT'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byKey(const Key('entry-input')), 'geprek 18rb');
    await tester.pump();

    expect(find.byType(EntryPreviewRow), findsOneWidget);
    expect(find.text('MAKAN'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('SIMPAN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.byType(HomeSkeleton), findsOneWidget);
    expect(find.byType(EntryScreen), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(repository.transactions, hasLength(1));
    expect(
      repository.transactions.any(
        (transaction) =>
            transaction.amountRp == 18000 &&
            transaction.note == 'geprek' &&
            transaction.category == Category.food,
      ),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'tablet entry previews and saves a transaction without overflow',
    (tester) async {
      final app = await _pumpEntry(tester, const Size(1280, 800));
      final repository = app.repository;

      await tester.tap(find.text('BUKA CATAT'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(
        find.byKey(const Key('entry-input')),
        'geprek 18rb',
      );
      await tester.pump();

      expect(find.byType(EntryPreviewRow), findsOneWidget);
      expect(find.text('MAKAN'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('SIMPAN'));
      await tester.pump();
      expect(find.byType(EntryScreen), findsNothing);
      expect(find.byType(HomeSkeleton), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 300));

      expect(repository.transactions, hasLength(1));
      expect(
        repository.transactions.any(
          (transaction) =>
              transaction.amountRp == 18000 &&
              transaction.note == 'geprek' &&
              transaction.category == Category.food,
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [const Size(360, 800), const Size(1280, 800)]) {
    testWidgets('manual category choice is learned at ${size.width}px', (
      tester,
    ) async {
      final app = await _pumpEntry(
        tester,
        size,
        operationDuration: const Duration(milliseconds: 300),
      );
      final before = await app.classifierRepository.loadCounts();

      await tester.tap(find.text('BUKA CATAT'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('entry-input')),
        'xyzquv 18rb',
      );
      await tester.pump();

      expect(find.text('PILIH KATEGORI'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'KULIAH'));
      await tester.pump();
      await tester.tap(find.text('SIMPAN'));
      await tester.pump();
      expect(find.byType(HomeSkeleton), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(EntryScreen), findsNothing);

      final after = await app.classifierRepository.loadCounts();
      expect(
        after.docCounts[Category.education],
        before.docCounts[Category.education]! + 3,
      );
      expect(app.repository.transactions.single.category, Category.education);
      expect(tester.takeException(), isNull);
    });

    testWidgets('missing amount is explained at ${size.width}px', (
      tester,
    ) async {
      await _pumpEntry(tester, size);
      await tester.tap(find.text('BUKA CATAT'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('entry-input')), 'geprek');
      await tester.pump();

      expect(find.text('NOMINALNYA MANA?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('entry panel closes when resizing across the breakpoint', (
    tester,
  ) async {
    await _pumpEntry(tester, const Size(360, 800));
    await tester.tap(find.text('BUKA CATAT'));
    await tester.pumpAndSettle();
    expect(find.byType(EntryScreen), findsOneWidget);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();

    expect(find.byType(EntryScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<_EntryTestApp> _pumpEntry(
  WidgetTester tester,
  Size size, {
  Duration operationDuration = Duration.zero,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repository = _RecordingTransactionRepository();
  final setup = await createSeededClassifierTestSetup();
  final container = ProviderContainer(
    overrides: [
      skeletonTimingProvider.overrideWithValue(
        SkeletonTiming(boot: Duration.zero, operation: operationDuration),
      ),
      transactionRepositoryProvider.overrideWith((ref) => repository),
      classifierRepositoryProvider.overrideWith((ref) => setup.repository),
      classifierSeedLoaderProvider.overrideWith(
        (ref) =>
            () async => setup.seedExamples,
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: BusyOverlay(
            skeleton: const HomeSkeleton(),
            child: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showEntryPanel(context),
                  child: const Text('BUKA CATAT'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return _EntryTestApp(container, repository, setup.repository);
}

class _EntryTestApp {
  const _EntryTestApp(
    this.container,
    this.repository,
    this.classifierRepository,
  );

  final ProviderContainer container;
  final _RecordingTransactionRepository repository;
  final InMemoryClassifierRepository classifierRepository;
}

class _RecordingTransactionRepository implements TransactionRepository {
  final List<Transaction> transactions = [];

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
