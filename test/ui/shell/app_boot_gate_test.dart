import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/features/transactions/data/in_memory_settings_repository.dart';
import 'package:kasku/features/transactions/data/in_memory_transaction_repository.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/theme/app_theme.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/ui/shell/app_boot_gate.dart';
import 'package:kasku/ui/widgets/skeleton/app_boot_skeleton.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_pulse.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';

import '../../helpers/classifier_test_setup.dart';

void main() {
  for (final size in [const Size(360, 800), const Size(1280, 800)]) {
    testWidgets('boot skeleton resolves at ${size.width}px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      final setup = await createSeededClassifierTestSetup();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            skeletonTimingProvider.overrideWithValue(
              const SkeletonTiming(
                boot: Duration(milliseconds: 200),
                operation: Duration(milliseconds: 100),
              ),
            ),
            transactionRepositoryProvider.overrideWith(
              (ref) => InMemoryTransactionRepository(),
            ),
            settingsRepositoryProvider.overrideWith(
              (ref) => InMemorySettingsRepository(),
            ),
            classifierRepositoryProvider.overrideWith(
              (ref) => setup.repository,
            ),
            classifierSeedLoaderProvider.overrideWith(
              (ref) =>
                  () async => setup.seedExamples,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          const Scaffold(body: Text('HALAMAN LAIN')),
                    ),
                  ),
                  child: const Text('APP READY'),
                ),
              ),
            ),
            builder: (context, child) => SkeletonPulse(
              child: AppBootGate(child: child ?? const SizedBox.shrink()),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AppBootSkeleton), findsOneWidget);
      final block = find.byType(SkeletonBlock).first;
      expect(
        tester
            .widget<Container>(
              find.descendant(of: block, matching: find.byType(Container)),
            )
            .color,
        Palette.surfaceHover,
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.byType(AppBootSkeleton), findsNothing);
      expect(find.text('APP READY'), findsOneWidget);
      await tester.tap(find.text('APP READY'));
      await tester.pumpAndSettle();
      expect(find.byType(AppBootSkeleton), findsNothing);
      expect(find.text('HALAMAN LAIN'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
