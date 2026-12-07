import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/insights/presentation/statistics_screen.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/features/insights/providers/statistics_provider.dart';
import 'package:kasku/features/transactions/data/in_memory_settings_repository.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/theme/app_theme.dart';
import 'package:kasku/core/operation_controller.dart';

import '../../../fixtures/demo_transactions.dart';

final _testNow = DateTime(2026, 12, 3);

void main() {
  for (final size in [
    const Size(360, 800),
    const Size(800, 800),
    const Size(1280, 800),
  ]) {
    testWidgets('statistics shows projection at ${size.width}px', (
      tester,
    ) async {
      final transactions = await loadDemoTransactions(now: _testNow);
      final container = _createContainer(transactions);
      addTearDown(container.dispose);
      _setViewport(tester, size);

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      final statistics = container
          .read(statisticsProvider)
          .when(
            data: (value) => value,
            loading: () => throw StateError('Statistik masih memuat.'),
            error: (error, stackTrace) =>
                Error.throwWithStackTrace(error, stackTrace),
          );
      expect(statistics.projectedSpending, hasLength(2));
      expect(find.byType(BarChart), findsOneWidget);
      expect(find.byType(LineChart), findsOneWidget);
      expect(find.text('CATAT PENGELUARAN DI 3 HARI BERBEDA'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              RegExp(r'Rp\d+\.\d').hasMatch(widget.data ?? ''),
        ),
        findsNothing,
      );
      final dateLabels = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^\d{1,2} [A-Za-z]{3}$').hasMatch(widget.data ?? ''),
      );
      final labelCount = dateLabels.evaluate().length;
      expect(labelCount, lessThanOrEqualTo(size.width < 800 ? 4 : 6));
      final labelRects = [
        for (var index = 0; index < labelCount; index++)
          tester.getRect(dateLabels.at(index)),
      ]..sort((a, b) => a.left.compareTo(b.left));
      for (var index = 0; index < labelRects.length - 1; index++) {
        expect(
          labelRects[index].right,
          lessThanOrEqualTo(labelRects[index + 1].left),
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('statistics handles empty history at ${size.width}px', (
      tester,
    ) async {
      final container = _createContainer(const <Transaction>[]);
      addTearDown(container.dispose);
      _setViewport(tester, size);

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      expect(find.text('BELUM ADA CATATAN'), findsOneWidget);
      expect(find.byType(BarChart), findsNothing);
      expect(find.byType(LineChart), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'statistics omits projection for insufficient data at ${size.width}px',
      (tester) async {
        final transactions = await loadDemoTransactions(now: _testNow);
        final container = _createContainer(transactions.take(1).toList());
        addTearDown(container.dispose);
        _setViewport(tester, size);

        await tester.pumpWidget(_app(container));
        await tester.pumpAndSettle();

        final statistics = container
            .read(statisticsProvider)
            .when(
              data: (value) => value,
              loading: () => throw StateError('Statistik masih memuat.'),
              error: (error, stackTrace) =>
                  Error.throwWithStackTrace(error, stackTrace),
            );
        expect(statistics.projectedSpending, isEmpty);
        expect(find.byType(LineChart), findsOneWidget);
        expect(
          find.text('CATAT PENGELUARAN DI 3 HARI BERBEDA'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

ProviderContainer _createContainer(List<Transaction> transactions) =>
    ProviderContainer(
      overrides: [
        skeletonTimingProvider.overrideWithValue(const SkeletonTiming.zero()),
        transactionRepositoryProvider.overrideWith(
          (ref) => InMemoryTransactionRepository(transactions: transactions),
        ),
        settingsRepositoryProvider.overrideWith(
          (ref) => InMemorySettingsRepository(),
        ),
        clockProvider.overrideWithValue(_testNow),
      ],
    );

Widget _app(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    theme: AppTheme.dark,
    builder: (context, child) {
      if (child == null) return const SizedBox.shrink();
      return MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child,
      );
    },
    home: const Scaffold(body: StatisticsScreen()),
  ),
);

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
