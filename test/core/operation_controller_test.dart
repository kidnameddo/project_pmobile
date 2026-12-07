import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/core/operation_controller.dart';

void main() {
  test('tracks busy state until the action completes', () async {
    final container = ProviderContainer(
      overrides: [
        skeletonTimingProvider.overrideWithValue(const SkeletonTiming.zero()),
      ],
    );
    addTearDown(container.dispose);
    final completer = Completer<void>();

    final operation = container
        .read(operationControllerProvider)
        .run(() => completer.future);
    expect(container.read(isBusyProvider), isTrue);
    completer.complete();
    await operation;

    expect(container.read(isBusyProvider), isFalse);
  });

  test('clears busy state and rethrows action failures', () async {
    final container = ProviderContainer(
      overrides: [
        skeletonTimingProvider.overrideWithValue(const SkeletonTiming.zero()),
      ],
    );
    addTearDown(container.dispose);
    final operation = container.read(operationControllerProvider).run<void>(
      () async {
        throw StateError('failed write');
      },
    );

    await expectLater(operation, throwsStateError);
    expect(container.read(isBusyProvider), isFalse);
  });

  test('meets the minimum duration for an immediate action', () async {
    final container = ProviderContainer(
      overrides: [
        skeletonTimingProvider.overrideWithValue(
          const SkeletonTiming(
            boot: Duration.zero,
            operation: Duration(milliseconds: 35),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final stopwatch = Stopwatch()..start();

    await container.read(operationControllerProvider).run(() async {});

    expect(
      stopwatch.elapsed,
      greaterThanOrEqualTo(const Duration(milliseconds: 30)),
    );
  });

  test('keeps busy state while parallel operations remain', () async {
    final container = ProviderContainer(
      overrides: [
        skeletonTimingProvider.overrideWithValue(const SkeletonTiming.zero()),
      ],
    );
    addTearDown(container.dispose);
    final first = Completer<void>();
    final second = Completer<void>();
    final controller = container.read(operationControllerProvider);
    final firstOperation = controller.run(() => first.future);
    final secondOperation = controller.run(() => second.future);

    first.complete();
    await firstOperation;
    expect(container.read(isBusyProvider), isTrue);
    second.complete();
    await secondOperation;

    expect(container.read(isBusyProvider), isFalse);
  });
}
