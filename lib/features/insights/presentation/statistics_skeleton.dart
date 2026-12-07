import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_cell.dart';

class StatisticsSkeleton extends StatelessWidget {
  const StatisticsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    return Padding(
      padding: EdgeInsets.all(phone ? Spacing.pagePhone : Spacing.pageTablet),
      child: phone
          ? const Column(
              children: [
                SkeletonCell(height: Spacing.chartHeightPhone),
                SkeletonCell(height: Spacing.chartHeightPhone),
              ],
            )
          : const Row(
              children: [
                Expanded(
                  child: SkeletonCell(height: Spacing.chartHeightTablet),
                ),
                Expanded(
                  child: SkeletonCell(height: Spacing.chartHeightTablet),
                ),
              ],
            ),
    );
  }
}
