import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/app_ready_provider.dart';
import 'package:kasku/core/constants.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/features/insights/providers/home_summary_provider.dart';
import 'package:kasku/features/insights/providers/statistics_provider.dart';
import 'package:kasku/features/transactions/providers/history_transactions_provider.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';

class SkeletonPulse extends ConsumerStatefulWidget {
  const SkeletonPulse({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends ConsumerState<SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  var _animationsDisabled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.bootSkeletonMinDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    _animationsDisabled = disabled;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active =
        ref.watch(appReadyProvider).isLoading ||
        ref.watch(isBusyProvider) ||
        ref.watch(transactionsProvider).isLoading ||
        ref.watch(appSettingsProvider).isLoading ||
        ref.watch(classifierServiceProvider).isLoading ||
        ref.watch(forecastProvider).isLoading ||
        ref.watch(homeSummaryProvider).isLoading ||
        ref.watch(statisticsProvider).isLoading ||
        ref.watch(historyTransactionsProvider).isLoading;
    if (_animationsDisabled || !active) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => _SkeletonPulseScope(
        animation: _controller,
        animationsDisabled: _animationsDisabled,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

class SkeletonPulseScope extends InheritedWidget {
  const SkeletonPulseScope({
    super.key,
    required this.animation,
    required this.animationsDisabled,
    required super.child,
  });

  final Animation<double>? animation;
  final bool animationsDisabled;

  static SkeletonPulseScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SkeletonPulseScope>();

  @override
  bool updateShouldNotify(SkeletonPulseScope oldWidget) =>
      animationsDisabled != oldWidget.animationsDisabled;
}

class _SkeletonPulseScope extends SkeletonPulseScope {
  const _SkeletonPulseScope({
    required super.animation,
    required super.animationsDisabled,
    required super.child,
  });
}
