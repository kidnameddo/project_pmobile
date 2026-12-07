import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/app.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/features/insights/presentation/forecast_summary_panel.dart';
import 'package:kasku/features/transactions/data/in_memory_settings_repository.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/transactions/presentation/transaction_detail_sheet.dart';
import 'package:kasku/features/transactions/presentation/history_skeleton.dart';
import 'package:kasku/features/transactions/providers/history_transactions_provider.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';

import 'fixtures/demo_transactions.dart';

import 'package:kasku/ml/category.dart';
import 'package:kasku/theme/app_theme.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/ui/shell/bottom_tab_bar.dart';
import 'package:kasku/ui/shell/right_panel.dart';
import 'package:kasku/ui/shell/side_nav.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/app_icon_button.dart';
import 'package:kasku/ui/widgets/data_table_view.dart';
import 'package:kasku/ui/widgets/usage_bar.dart';

void main() {
  testWidgets(
    'phone home has bottom tabs without side navigation or overflow',
    (tester) async {
      final app = await _pumpKasKu(tester, const Size(360, 800));

      expect(find.byType(BottomTabBar), findsOneWidget);
      expect(find.byType(SideNav), findsNothing);
      expect(find.text('CATAT'), findsOneWidget);
      expect(find.text('URUTKAN'), findsNothing);
      expect(find.text('CARI CATATAN'), findsNothing);
      expect(tester.takeException(), isNull);
      app.router.dispose();
      app.container.dispose();
    },
  );

  testWidgets('phone home fits the narrow Chrome viewport', (tester) async {
    final app = await _pumpKasKu(tester, const Size(355, 700));

    expect(find.byType(BottomTabBar), findsOneWidget);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets('wide home has side navigation and right panel', (tester) async {
    final app = await _pumpKasKu(tester, const Size(1280, 800));

    expect(find.byType(SideNav), findsOneWidget);
    expect(find.byType(RightPanel), findsOneWidget);
    expect(find.byType(BottomTabBar), findsNothing);
    expect(find.text('CATAT'), findsOneWidget);
    expect(find.text('URUTKAN'), findsNothing);
    expect(find.text('CARI CATATAN'), findsNothing);
    final panelRect = tester.getRect(find.byType(RightPanel));
    expect(panelRect.top, Spacing.topBarHeight);
    expect(panelRect.height, 800 - Spacing.topBarHeight);
    expect(find.text('PILIH CATATAN'), findsNothing);
    expect(find.text('UANG SAKU MASUK'), findsOneWidget);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets('RightPanel details are exclusive to history', (tester) async {
    final app = await _pumpKasKu(tester, const Size(1280, 800));
    expect(find.text('PILIH CATATAN'), findsNothing);

    app.router.go('/statistik');
    await tester.pumpAndSettle();
    expect(find.text('PILIH CATATAN'), findsNothing);
    app.router.go('/pengaturan');
    await tester.pumpAndSettle();
    expect(find.text('PILIH CATATAN'), findsNothing);
    expect(find.text('UANG SAKU MASUK'), findsOneWidget);

    app.router.go('/riwayat');
    await tester.pumpAndSettle();
    expect(find.text('PILIH CATATAN'), findsOneWidget);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets('history fits at phone width', (tester) async {
    final app = await _pumpKasKu(tester, const Size(360, 800));
    app.router.go('/riwayat');
    await tester.pumpAndSettle();

    expect(find.byType(BottomTabBar), findsOneWidget);
    expect(find.byType(SideNav), findsNothing);
    expect(find.byType(DataTableView), findsOneWidget);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets('history fits at wide width', (tester) async {
    final app = await _pumpKasKu(tester, const Size(1280, 800));
    app.router.go('/riwayat');
    await tester.pumpAndSettle();

    expect(find.byType(SideNav), findsOneWidget);
    expect(find.byType(RightPanel), findsOneWidget);
    expect(find.byType(BottomTabBar), findsNothing);
    expect(find.byType(DataTableView), findsOneWidget);
    expect(find.text('PILIH CATATAN'), findsOneWidget);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets('category filter narrows history transactions', (tester) async {
    final app = await _pumpKasKu(tester, const Size(360, 800));
    final all = app.container.read(transactionsProvider).asData!.value;
    app.router.go('/riwayat?category=food');
    await tester.pumpAndSettle();

    final filtered = app.container
        .read(historyTransactionsProvider)
        .asData!
        .value;
    expect(filtered.length, lessThan(all.length));
    expect(
      filtered.every((transaction) => transaction.category == Category.food),
      isTrue,
    );
    expect(find.text('Nasi ayam geprek + es teh'), findsOneWidget);
    expect(find.text('KRL ke kampus'), findsNothing);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets(
    'phone history deletion is permanent and only available in details',
    (tester) async {
      final app = await _pumpKasKu(tester, const Size(360, 800));
      app.router.go('/riwayat');
      await tester.pumpAndSettle();

      const note = 'Nasi ayam geprek + es teh';
      expect(find.byType(Dismissible), findsNothing);
      await tester.tap(find.text(note).first);
      await tester.pumpAndSettle();
      expect(find.byType(TransactionDetailSheet), findsOneWidget);

      await tester.tap(find.byTooltip('Hapus catatan'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionDetailSheet), findsNothing);
      expect(find.text(note), findsNothing);
      expect(find.text('URUNGKAN'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
      app.router.dispose();
      app.container.dispose();
    },
  );

  testWidgets('wide history details clear after permanent delete', (
    tester,
  ) async {
    final app = await _pumpKasKu(tester, const Size(1280, 800));
    app.router.go('/riwayat');
    await tester.pumpAndSettle();

    const note = 'Nasi ayam geprek + es teh';
    await tester.tap(find.text(note).first);
    await tester.pumpAndSettle();
    expect(find.text(note), findsNWidgets(2));
    expect(find.byTooltip('Hapus catatan'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus catatan'));
    await tester.pumpAndSettle();
    expect(find.text(note), findsNothing);
    expect(find.text('PILIH CATATAN'), findsOneWidget);
    expect(find.text('URUNGKAN'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  for (final size in [const Size(360, 800), const Size(1280, 800)]) {
    testWidgets('single delete shows a skeleton at ${size.width}px', (
      tester,
    ) async {
      final app = await _pumpKasKu(
        tester,
        size,
        operationDuration: const Duration(milliseconds: 300),
      );
      app.router.go('/riwayat');
      await tester.pumpAndSettle();
      const note = 'Nasi ayam geprek + es teh';
      await tester.tap(find.text(note).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hapus catatan'));
      await tester.pump();

      expect(find.byType(HistorySkeleton), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text(note), findsNothing);
      expect(tester.takeException(), isNull);
      app.router.dispose();
      app.container.dispose();
    });
  }

  testWidgets('phone detail sheet deletes permanently without overflow', (
    tester,
  ) async {
    final app = await _pumpKasKu(tester, const Size(360, 800));
    app.router.go('/riwayat');
    await tester.pumpAndSettle();

    const note = 'Nasi ayam geprek + es teh';
    await tester.tap(find.text(note).first);
    await tester.pumpAndSettle();

    expect(find.byType(TransactionDetailSheet), findsOneWidget);
    final sheetRect = tester.getRect(find.byType(BottomSheet));
    expect(sheetRect.left, 0);
    expect(sheetRect.width, 360);
    expect(sheetRect.height, lessThan(640));
    final deleteButton = find.ancestor(
      of: find.byTooltip('Hapus catatan'),
      matching: find.byType(AppIconButton),
    );
    expect(deleteButton, findsOneWidget);
    expect(tester.getRect(deleteButton).width, 44);

    await tester.tap(find.byTooltip('Hapus catatan'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionDetailSheet), findsNothing);
    expect(find.text(note), findsNothing);
    expect(find.text('URUNGKAN'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(Dismissible), findsNothing);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets('settings shows one forecast summary at every breakpoint', (
    tester,
  ) async {
    for (final size in [
      const Size(360, 800),
      const Size(800, 800),
      const Size(1280, 800),
    ]) {
      final app = await _pumpKasKu(tester, size);
      app.router.go('/pengaturan');
      await tester.pumpAndSettle();

      expect(find.byType(ForecastSummaryPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
      app.router.dispose();
      app.container.dispose();
    }
  });

  testWidgets('settings forecast updates after allowance is saved', (
    tester,
  ) async {
    final app = await _pumpKasKu(tester, const Size(360, 800));
    app.router.go('/pengaturan');
    await tester.pumpAndSettle();
    final before = app.container.read(forecastProvider).asData!.value;

    await tester.enterText(find.byType(TextFormField).first, '2500000');
    await tester.tap(find.text('SIMPAN'));
    await tester.pumpAndSettle();

    final after = app.container.read(forecastProvider).asData!.value;
    expect(after.remainingRp, before.remainingRp + 1000000);
    expect(find.text('PENGATURAN TERSIMPAN'), findsOneWidget);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets('phone detail sheet closes when crossing breakpoint', (
    tester,
  ) async {
    final app = await _pumpKasKu(tester, const Size(360, 800));
    app.router.go('/riwayat');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nasi ayam geprek + es teh').first);
    await tester.pumpAndSettle();
    expect(find.byType(TransactionDetailSheet), findsOneWidget);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();

    expect(find.byType(TransactionDetailSheet), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
    app.router.dispose();
    app.container.dispose();
  });

  testWidgets('AppButton solid and outline variants invoke actions', (
    tester,
  ) async {
    var solidPressed = false;
    var outlinePressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          backgroundColor: Palette.bg,
          body: Row(
            children: [
              AppButton(
                label: 'SIMPAN',
                variant: AppButtonVariant.solid,
                onPressed: () => solidPressed = true,
              ),
              AppButton(
                label: 'BATAL',
                variant: AppButtonVariant.outline,
                onPressed: () => outlinePressed = true,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('SIMPAN'));
    await tester.tap(find.text('BATAL'));

    expect(solidPressed, isTrue);
    expect(outlinePressed, isTrue);
    expect(find.byType(AppButton), findsNWidgets(2));
  });

  testWidgets('UsageBar displays percentage without layout errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          backgroundColor: Palette.bg,
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: UsageBar(fraction: 0.6, tone: Palette.accent, label: '60%'),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('60%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<({GoRouter router, ProviderContainer container})> _pumpKasKu(
  WidgetTester tester,
  Size size, {
  Duration operationDuration = Duration.zero,
}) async {
  final now = DateTime(2026, 12, 5);
  final demoTransactions = await loadDemoTransactions(now: now);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      skeletonTimingProvider.overrideWithValue(
        SkeletonTiming(boot: Duration.zero, operation: operationDuration),
      ),
      transactionRepositoryProvider.overrideWith(
        (ref) => InMemoryTransactionRepository(transactions: demoTransactions),
      ),
      settingsRepositoryProvider.overrideWith(
        (ref) => InMemorySettingsRepository(),
      ),
      clockProvider.overrideWithValue(now),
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
