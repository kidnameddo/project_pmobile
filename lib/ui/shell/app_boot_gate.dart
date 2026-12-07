import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/app_ready_provider.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/ui/widgets/skeleton/app_boot_skeleton.dart';

class AppBootGate extends ConsumerWidget {
  const AppBootGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(appReadyProvider);
    if (ready.hasValue || ready.hasError) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        AbsorbPointer(child: ExcludeSemantics(child: child)),
        const Positioned.fill(
          child: AbsorbPointer(
            child: ExcludeSemantics(
              child: ColoredBox(color: Palette.bg, child: AppBootSkeleton()),
            ),
          ),
        ),
      ],
    );
  }
}
