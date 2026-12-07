import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_cell.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_table_rows.dart';

class AppBootSkeleton extends StatelessWidget {
  const AppBootSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < Breakpoints.phone;
    final wide = width >= Breakpoints.wide;
    final navWidth = width < Breakpoints.wide
        ? Spacing.sideNavRailWidth
        : Spacing.sideNavWideWidth;
    return ColoredBox(
      color: Palette.bg,
      child: Column(
        children: [
          Container(
            height: Spacing.topBarHeight,
            padding: const EdgeInsets.all(Spacing.pagePhone),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Palette.line)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBlock(height: Spacing.skeletonHeadingHeight),
                SkeletonBlock(
                  height: Spacing.skeletonHeadingHeight,
                  width: Spacing.skeletonHeadingHeight,
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                if (!phone)
                  SizedBox(
                    width: navWidth,
                    child: const SizedBox.expand(
                      child: ColoredBox(color: Palette.surface),
                    ),
                  ),
                Expanded(child: _content(phone, wide)),
                if (wide)
                  const SizedBox(
                    width: Spacing.rightPanelWidth,
                    child: Padding(
                      padding: EdgeInsets.all(Spacing.pageTablet),
                      child: SkeletonCell(
                        height: Spacing.skeletonCategoryCellTabletHeight,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (phone)
            const SizedBox(
              height: Spacing.tabBarHeight,
              child: SkeletonBlock(
                height: Spacing.tabBarHeight,
                width: double.infinity,
              ),
            ),
        ],
      ),
    );
  }

  Widget _content(bool phone, bool wide) {
    final columns = phone
        ? 2
        : wide
        ? 4
        : 3;
    final categoryColumns = phone
        ? 1
        : wide
        ? 4
        : 3;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SkeletonBlock(height: Spacing.skeletonHeadingHeight),
        const SizedBox(height: Spacing.sectionGap),
        _grid(4, columns, Spacing.skeletonKpiCellHeight),
        const SizedBox(height: Spacing.sectionGap),
        _grid(
          6,
          categoryColumns,
          phone
              ? Spacing.skeletonCategoryCellPhoneHeight
              : Spacing.skeletonCategoryCellTabletHeight,
        ),
        if (!phone) ...[
          const SizedBox(height: Spacing.sectionGap),
          SkeletonTableRows(count: 4, phone: false),
        ],
      ],
    );
    return Padding(
      padding: EdgeInsets.all(phone ? Spacing.pagePhone : Spacing.pageTablet),
      child: SingleChildScrollView(child: content),
    );
  }

  Widget _grid(int count, int columns, double height) => LayoutBuilder(
    builder: (context, constraints) {
      final itemWidth = constraints.maxWidth / columns;
      return Wrap(
        children: [
          for (var index = 0; index < count; index++)
            SizedBox(
              width: itemWidth,
              child: SkeletonCell(height: height),
            ),
        ],
      );
    },
  );
}
