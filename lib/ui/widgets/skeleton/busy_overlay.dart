import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/theme/palette.dart';

class BusyOverlay extends ConsumerWidget {
  const BusyOverlay({
    super.key,
    required this.skeleton,
    required this.child,
    this.loading = false,
  });

  final Widget skeleton;
  final Widget child;
  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = loading || ref.watch(isBusyProvider);
    return Stack(
      children: [
        AbsorbPointer(
          absorbing: busy,
          child: ExcludeSemantics(excluding: busy, child: child),
        ),
        if (busy)
          Positioned.fill(
            child: AbsorbPointer(
              child: ExcludeSemantics(
                child: ColoredBox(color: Palette.bg, child: skeleton),
              ),
            ),
          ),
      ],
    );
  }
}
