import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_block.dart';

class SettingsSkeleton extends StatelessWidget {
  const SettingsSkeleton({super.key});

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
            height: Spacing.fontMonoDefault,
            width: Spacing.chartAxisWidth,
          ),
          const SkeletonBlock(
            height: Spacing.skeletonSettingsFieldHeight,
            width: double.infinity,
          ),
          const SizedBox(height: Spacing.sectionGap),
          const SkeletonBlock(
            height: Spacing.fontMonoDefault,
            width: Spacing.chartAxisWidth,
          ),
          const SkeletonBlock(
            height: Spacing.skeletonSettingsFieldHeight,
            width: double.infinity,
          ),
          const SizedBox(height: Spacing.sectionGap),
          const SkeletonBlock(
            height: Spacing.phoneTapTarget,
            width: Spacing.chartAxisWidth,
          ),
        ],
      ),
    );
  }
}
