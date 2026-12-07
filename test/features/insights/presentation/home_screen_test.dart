import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/app.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/features/transactions/data/in_memory_settings_repository.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/theme/app_theme.dart';
import 'package:kasku/core/operation_controller.dart';

import '../../../fixtures/demo_transactions.dart';

final _testNow = DateTime(2026, 12, 5);

void main() {
  for (final size in [
    const Size(360, 800),
    const Size(800, 800),
    const Size(1280, 800),
  ]) {
    testWidgets('home explains insufficient forecast at ${size.width}px', (
      tester,
    ) async {
      final app = await _pumpHome(
        tester,
        size: size,
        transactions: const <Transaction>[],
        allowanceRp: 1500000,
      );

      expect(
        find.text(
          'Catat pengeluaran di 3 hari berbeda supaya proyeksi muncul.',
        ),
        findsWidgets,
      );
      expect(find.text('—'), findsWidgets);
      expect(find.text('DATA BELUM CUKUP'), findsOneWidget);
      expect(tester.takeException(), isNull);
      app.router.dispose();
      app.container.dispose();
    });

    testWidgets('home shows overspent budget at ${size.width}px', (
      tester,
    ) async {
      final transactions = await loadDemoTransactions(now: _testNow);
      final app = await _pumpHome(
        tester,
        size: size,
        transactions: transactions,
        allowanceRp: 170000,
      );

      expect(
        find.text('Uang sakumu sudah habis, kelebihan Rp70.000.'),
        findsWidgets,
      );
      expect(find.text('-Rp70.000'), findsWidgets);
      expect(find.text('MELEBIHI UANG SAKU'), findsOneWidget);
      expect(find.text('HABIS'), findsWidgets);
      expect(tester.takeException(), isNull);
      app.router.dispose();
      app.container.dispose();
    });
  }
}

Future<({GoRouter router, ProviderContainer container})> _pumpHome(
  WidgetTester tester, {
  required Size size,
  required List<Transaction> transactions,
  required int allowanceRp,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final settingsRepository = InMemorySettingsRepository();
  await settingsRepository.update(
    AppSettings(monthlyAllowanceRp: allowanceRp, cycleStartDay: 1),
  );
  final container = ProviderContainer(
    overrides: [
      skeletonTimingProvider.overrideWithValue(const SkeletonTiming.zero()),
      transactionRepositoryProvider.overrideWith(
        (ref) => InMemoryTransactionRepository(transactions: transactions),
      ),
      settingsRepositoryProvider.overrideWith((ref) => settingsRepository),
      clockProvider.overrideWithValue(_testNow),
    ],
  );
  final router = createAppRouter();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.dark, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return (router: router, container: container);
}
