import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';

class SkeletonTableRows extends StatelessWidget {
  const SkeletonTableRows({
    super.key,
    required this.count,
    required this.phone,
  });

  final int count;
  final bool phone;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var index = 0; index < count; index++)
        Container(
          height: phone ? Spacing.phoneTableRowHeight : Spacing.tableRowHeight,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.cellPhone),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Palette.line)),
          ),
          child: phone
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SkeletonBlock(height: Spacing.fontMonoTag),
                        SkeletonBlock(
                          height: Spacing.fontMonoTag,
                          width: Spacing.chartAxisWidth,
                        ),
                      ],
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SkeletonBlock(
                          height: Spacing.fontMonoTag,
                          width: Spacing.chartAxisWidth,
                        ),
                        SkeletonBlock(
                          height: Spacing.fontMonoTag,
                          width: Spacing.chartAxisWidth,
                        ),
                      ],
                    ),
                  ],
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SkeletonBlock(
                      height: Spacing.fontMonoTag,
                      width: Spacing.chartAxisWidth,
                    ),
                    SkeletonBlock(height: Spacing.fontMonoTag),
                    SkeletonBlock(
                      height: Spacing.fontMonoTag,
                      width: Spacing.chartAxisWidth,
                    ),
                  ],
                ),
        ),
    ],
  );
}
