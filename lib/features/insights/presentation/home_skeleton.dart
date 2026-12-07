import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_cell.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_table_rows.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    return SingleChildScrollView(
      padding: EdgeInsets.all(phone ? Spacing.pagePhone : Spacing.pageTablet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonBlock(height: Spacing.skeletonHeadingHeight),
          const SizedBox(height: Spacing.sectionGap),
          _cells(4, phone ? 2 : 4, Spacing.skeletonKpiCellHeight),
          const SizedBox(height: Spacing.sectionGap),
          _cells(
            8,
            phone ? 1 : 3,
            phone
                ? Spacing.skeletonCategoryCellPhoneHeight
                : Spacing.skeletonCategoryCellTabletHeight,
          ),
          const SizedBox(height: Spacing.sectionGap),
          const SkeletonBlock(height: Spacing.skeletonHeadingHeight),
          SkeletonTableRows(count: 5, phone: phone),
        ],
      ),
    );
  }

  Widget _cells(int count, int columns, double height) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth / columns;
      return Wrap(
        children: [
          for (var index = 0; index < count; index++)
            SizedBox(
              width: width,
              child: SkeletonCell(height: height),
            ),
        ],
      );
    },
  );
}
