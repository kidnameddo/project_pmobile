import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';

class SkeletonCell extends StatelessWidget {
  const SkeletonCell({super.key, required this.height, this.blockCount = 2});

  final double height;
  final int blockCount;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: const EdgeInsets.all(Spacing.cellPhone),
    decoration: BoxDecoration(
      color: Palette.surface,
      border: Border.all(color: Palette.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var index = 0; index < blockCount; index++)
          SkeletonBlock(
            height: Spacing.fontMonoTag,
            width: index == 0 ? null : Spacing.chartAxisWidth,
          ),
      ],
    ),
  );
}
