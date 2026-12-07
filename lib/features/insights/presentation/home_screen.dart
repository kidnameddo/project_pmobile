import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/presentation/entry_flow.dart';
import 'package:kasku/features/insights/presentation/home_skeleton.dart';
import 'package:kasku/features/insights/providers/home_summary_provider.dart';
import 'package:kasku/ui/widgets/error_state.dart';
import 'package:kasku/features/insights/presentation/home_overview_content.dart';
import 'package:kasku/ui/widgets/skeleton/busy_overlay.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _forecastVisible = true;

  @override
  Widget build(BuildContext context) {
    final summaryState = ref.watch(homeSummaryProvider);

    return summaryState.when(
      loading: () => const HomeSkeleton(),
      error: (error, stackTrace) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(homeSummaryProvider),
      ),
      data: (summary) => BusyOverlay(
        loading: summaryState.isLoading,
        skeleton: const HomeSkeleton(),
        child: HomeOverviewContent(
          summary: summary,
          forecastVisible: _forecastVisible,
          onCloseForecast: () => setState(() => _forecastVisible = false),
          onAdd: () => showEntryPanel(context),
        ),
      ),
    );
  }
}
