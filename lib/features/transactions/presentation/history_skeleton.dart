import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_table_rows.dart';

class HistorySkeleton extends StatelessWidget {
  const HistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    return Padding(
      padding: EdgeInsets.all(phone ? Spacing.pagePhone : Spacing.pageTablet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonBlock(height: Spacing.skeletonHeadingHeight),
          const SizedBox(height: Spacing.sectionGap),
          const SkeletonBlock(
            height: Spacing.skeletonFilterHeight,
            width: double.infinity,
          ),
          const SizedBox(height: Spacing.sectionGap),
          Expanded(child: SkeletonTableRows(count: 8, phone: phone)),
        ],
      ),
    );
  }
}
