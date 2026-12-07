import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/operation_controller.dart';

Future<ProviderContainer> pumpApp(
  WidgetTester tester,
  Widget app, {
  SkeletonTiming timing = const SkeletonTiming.zero(),
  ProviderContainer Function(SkeletonTiming timing)? containerFactory,
}) async {
  final container =
      containerFactory?.call(timing) ??
      ProviderContainer(
        overrides: [skeletonTimingProvider.overrideWithValue(timing)],
      );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: app),
  );
  return container;
}
