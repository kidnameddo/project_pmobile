import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/core/constants.dart';

class SkeletonTiming {
  const SkeletonTiming({required this.boot, required this.operation});

  const SkeletonTiming.production()
    : boot = AppConstants.bootSkeletonMinDuration,
      operation = AppConstants.operationSkeletonMinDuration;

  const SkeletonTiming.zero() : boot = Duration.zero, operation = Duration.zero;

  final Duration boot;
  final Duration operation;
}

final skeletonTimingProvider = Provider<SkeletonTiming>(
  (ref) => const SkeletonTiming.production(),
);

final _busyOperationCountProvider =
    NotifierProvider<_BusyOperationCountNotifier, int>(
      _BusyOperationCountNotifier.new,
    );

final isBusyProvider = Provider<bool>(
  (ref) => ref.watch(_busyOperationCountProvider) > 0,
);

final operationControllerProvider = Provider<OperationController>(
  (ref) => OperationController._(
    ref.read(_busyOperationCountProvider.notifier),
    ref.watch(skeletonTimingProvider),
  ),
);

class OperationController {
  const OperationController._(this._counter, this._timing);

  final _BusyOperationCountNotifier _counter;
  final SkeletonTiming _timing;

  Future<T> run<T>(Future<T> Function() action, {Duration? minDuration}) async {
    _counter.increment();
    final minimumWait = Future<void>.delayed(minDuration ?? _timing.operation);
    try {
      final result = await Future<T>.sync(action);
      await minimumWait;
      return result;
    } finally {
      await minimumWait;
      _counter.decrement();
    }
  }
}

class _BusyOperationCountNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;

  void decrement() {
    if (state == 0) {
      throw StateError('Tidak ada operasi aktif untuk dihentikan.');
    }
    state--;
  }
}
