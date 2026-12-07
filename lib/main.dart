import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/app.dart';
import 'package:kasku/theme/app_theme.dart';
import 'package:kasku/ui/shell/app_boot_gate.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_pulse.dart';

void main() {
  runApp(ProviderScope(child: KasKuApp(router: createAppRouter())));
}

class KasKuApp extends ConsumerWidget {
  const KasKuApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'KasKu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
      builder: (context, child) => SkeletonPulse(
        child: AppBootGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
