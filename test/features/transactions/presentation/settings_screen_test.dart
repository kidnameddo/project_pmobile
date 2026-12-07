import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/entry/data/in_memory_classifier_repository.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/domain/settings_repository.dart';
import 'package:kasku/features/insights/presentation/forecast_summary_panel.dart';
import 'package:kasku/features/transactions/presentation/settings_screen.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/theme/app_theme.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';
import 'package:kasku/ml/category.dart';

import '../../../helpers/classifier_test_setup.dart';
import '../../../helpers/pump_app.dart';
import '../../../fixtures/demo_transactions.dart';

void main() {
  for (final size in [
    const Size(360, 800),
    const Size(800, 800),
    const Size(1280, 800),
  ]) {
    testWidgets('settings omits about and version text at ${size.width}px', (
      tester,
    ) async {
      await _pumpSettings(tester, size, _SettingsTestRepository());
      await tester.pumpAndSettle();

      expect(find.text('TENTANG'), findsNothing);
      expect(find.textContaining('KASKU V'), findsNothing);
      expect(find.textContaining('VERSI'), findsNothing);
      if (size.width < 1100) {
        expect(find.byType(ForecastSummaryPanel), findsOneWidget);
      } else {
        expect(find.byType(ForecastSummaryPanel), findsNothing);
      }
    });

    testWidgets(
      'settings action buttons align with form labels at ${size.width}px',
      (tester) async {
        await _pumpSettings(tester, size, _SettingsTestRepository());
        await tester.pumpAndSettle();

        final formLabelLeft = tester
            .getTopLeft(find.text('UANG SAKU BULANAN'))
            .dx;
        for (final label in ['SIMPAN', 'ISI DATA CONTOH', 'RESET MODEL']) {
          final button = find.ancestor(
            of: find.text(label),
            matching: find.byType(AppButton),
          );
          expect(button, findsOneWidget);
          expect(tester.getTopLeft(button).dx, closeTo(formLabelLeft, 1));
        }
        expect(tester.takeException(), isNull);
      },
    );

    for (final invalidDay in ['0', '32']) {
      testWidgets('rejects cycle day $invalidDay at ${size.width}px', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final settingsRepository = _SettingsTestRepository();
        await _pumpSettings(
          tester,
          size,
          settingsRepository,
          operationDuration: const Duration(milliseconds: 300),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).at(1), invalidDay);
        await tester.tap(find.text('SIMPAN'));
        await tester.pump();
        expect(find.byType(SkeletonBlock), findsNothing);
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('TANGGAL HARUS ANTARA 1-31'), findsOneWidget);
        expect(settingsRepository.settings, AppSettings.defaults);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('accepts cycle day 31 at ${size.width}px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final settingsRepository = _SettingsTestRepository();
      await _pumpSettings(
        tester,
        size,
        settingsRepository,
        operationDuration: const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(1), '31');
      await tester.tap(find.text('SIMPAN'));
      await tester.pump();
      expect(find.byType(SkeletonBlock), findsWidgets);
      await tester.pump(const Duration(milliseconds: 300));

      expect(settingsRepository.settings.cycleStartDay, 31);
      expect(find.text('PENGATURAN TERSIMPAN'), findsOneWidget);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).last)
            .controller
            .text,
        '31',
      );
    });

    testWidgets(
      'demo insertion shows skeleton and completion at ${size.width}px',
      (tester) async {
        final app = await _pumpSettings(
          tester,
          size,
          _SettingsTestRepository(),
          operationDuration: const Duration(milliseconds: 300),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        await tester.ensureVisible(find.text('ISI DATA CONTOH'));
        final demoButton = find.ancestor(
          of: find.text('ISI DATA CONTOH'),
          matching: find.byType(AppButton),
        );
        expect(tester.widget<AppButton>(demoButton).onPressed, isNotNull);
        await tester.tap(find.text('ISI DATA CONTOH'));
        await tester.pump();

        expect(find.byType(SkeletonBlock), findsWidgets);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();

        expect(
          app.container.read(transactionsProvider).asData?.value,
          hasLength(40),
        );
        expect(find.text('DATA CONTOH DITAMBAHKAN'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'bulk delete confirms count and clears history at ${size.width}px',
      (tester) async {
        final app = await _pumpSettings(
          tester,
          size,
          _SettingsTestRepository(),
          transactions: [
            _transaction('one', DateTime(2026, 12, 1)),
            _transaction('two', DateTime(2026, 12, 2)),
          ],
          operationDuration: const Duration(milliseconds: 300),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('HAPUS SEMUA RIWAYAT'));
        await tester.tap(find.text('HAPUS SEMUA RIWAYAT'));
        await tester.pumpAndSettle();

        expect(find.text('2 catatan akan dihapus permanen.'), findsOneWidget);
        await tester.tap(find.text('BATAL'));
        await tester.pumpAndSettle();
        expect(
          app.container.read(transactionsProvider).asData?.value,
          hasLength(2),
        );

        await tester.ensureVisible(find.text('HAPUS SEMUA RIWAYAT'));
        await tester.tap(find.text('HAPUS SEMUA RIWAYAT'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('HAPUS'));
        await tester.pump();
        expect(find.byType(SkeletonBlock), findsWidgets);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();

        expect(app.container.read(transactionsProvider).asData?.value, isEmpty);
        expect(find.text('SEMUA RIWAYAT DIHAPUS'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'bulk delete is disabled for empty history at ${size.width}px',
      (tester) async {
        await _pumpSettings(tester, size, _SettingsTestRepository());
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('HAPUS SEMUA RIWAYAT'));

        final deleteButton = find.ancestor(
          of: find.text('HAPUS SEMUA RIWAYAT'),
          matching: find.byType(AppButton),
        );
        expect(tester.widget<AppButton>(deleteButton).onPressed, isNull);
      },
    );

    testWidgets('BATAL keeps classifier counts unchanged at ${size.width}px', (
      tester,
    ) async {
      final app = await _pumpSettings(
        tester,
        size,
        _SettingsTestRepository(),
        operationDuration: const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();
      final before = await app.classifierRepository.loadCounts();

      await tester.ensureVisible(find.text('RESET MODEL'));
      await tester.tap(find.text('RESET MODEL'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('BATAL'));
      await tester.pumpAndSettle();

      final after = await app.classifierRepository.loadCounts();
      expect(after.tokenCounts, before.tokenCounts);
      expect(after.docCounts, before.docCounts);
      expect(find.text('MODEL DIKEMBALIKAN KE AWAL'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RESET restores seed counts at ${size.width}px', (
      tester,
    ) async {
      final app = await _pumpSettings(
        tester,
        size,
        _SettingsTestRepository(),
        operationDuration: const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();
      final seededCounts = await app.classifierRepository.loadCounts();
      await app.classifierRepository.clear();

      await tester.ensureVisible(find.text('RESET MODEL'));
      await tester.tap(find.text('RESET MODEL'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('RESET').last);
      await tester.pump();
      expect(find.byType(SkeletonBlock), findsWidgets);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      final after = await app.classifierRepository.loadCounts();
      expect(after.tokenCounts, seededCounts.tokenCounts);
      expect(after.docCounts, seededCounts.docCounts);
      expect(find.text('MODEL DIKEMBALIKAN KE AWAL'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<_SettingsTestApp> _pumpSettings(
  WidgetTester tester,
  Size size,
  _SettingsTestRepository settingsRepository, {
  List<Transaction> transactions = const [],
  Duration operationDuration = Duration.zero,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final setup = await createSeededClassifierTestSetup();
  final transactionRepository = InMemoryTransactionRepository(
    transactions: transactions,
  );
  final container = await pumpApp(
    tester,
    MaterialApp(
      theme: AppTheme.dark,
      home: const Scaffold(body: SettingsScreen()),
    ),
    timing: SkeletonTiming(boot: Duration.zero, operation: operationDuration),
    containerFactory: (timing) => ProviderContainer(
      overrides: [
        skeletonTimingProvider.overrideWithValue(timing),
        settingsRepositoryProvider.overrideWith((ref) => settingsRepository),
        transactionRepositoryProvider.overrideWith(
          (ref) => transactionRepository,
        ),
        classifierRepositoryProvider.overrideWith((ref) => setup.repository),
        classifierSeedLoaderProvider.overrideWith(
          (ref) =>
              () async => setup.seedExamples,
        ),
        demoTransactionsLoaderProvider.overrideWith(
          (ref) =>
              (now) => loadDemoTransactions(now: now),
        ),
      ],
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
  return _SettingsTestApp(setup.repository, container);
}

class _SettingsTestApp {
  const _SettingsTestApp(this.classifierRepository, this.container);

  final InMemoryClassifierRepository classifierRepository;
  final ProviderContainer container;
}

Transaction _transaction(String id, DateTime createdAt) => Transaction(
  id: id,
  amountRp: 18000,
  note: 'ayam geprek',
  category: Category.food,
  createdAt: createdAt,
);

class _SettingsTestRepository implements SettingsRepository {
  AppSettings settings = AppSettings.defaults;

  @override
  Stream<AppSettings> watch() => Stream.value(settings);

  @override
  Future<void> update(AppSettings settings) async {
    this.settings = settings;
  }
}
