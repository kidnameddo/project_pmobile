import 'package:go_router/go_router.dart';
import 'package:kasku/features/insights/presentation/statistics_screen.dart';
import 'package:kasku/features/transactions/presentation/settings_screen.dart';
import 'package:kasku/features/insights/presentation/home_screen.dart';
import 'package:kasku/features/transactions/presentation/history_screen.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/ui/shell/app_shell.dart';

GoRouter createAppRouter() => GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/riwayat',
          builder: (context, state) {
            final category = _categoryFromRoute(
              state.uri.queryParameters['category'],
            );
            return HistoryScreen(
              initialCategory: category,
              initialSelectedId: state.uri.queryParameters['selected'],
              focusSearch: state.uri.queryParameters['focusSearch'] == 'true',
            );
          },
        ),
        GoRoute(
          path: '/statistik',
          builder: (context, state) => const StatisticsScreen(),
        ),
        GoRoute(
          path: '/pengaturan',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);

Category? _categoryFromRoute(String? value) {
  for (final category in Category.values) {
    if (category.name == value) return category;
  }
  return null;
}
