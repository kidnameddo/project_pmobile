import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';

class PanelSkeleton extends StatelessWidget {
  const PanelSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SkeletonBlock(height: Spacing.skeletonHeadingHeight),
      SizedBox(height: Spacing.sectionGap),
      SkeletonBlock(height: Spacing.fontAmountKpi),
      SizedBox(height: Spacing.sectionGap),
      SkeletonBlock(height: Spacing.fontBody),
      SizedBox(height: Spacing.fontBody),
      SkeletonBlock(height: Spacing.fontBody),
    ],
  );
}
