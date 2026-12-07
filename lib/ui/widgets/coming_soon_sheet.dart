import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_tag.dart';

Future<void> showComingSoonSheet(
  BuildContext context, {
  required String feature,
}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Palette.surface,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
  builder: (context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(Spacing.pagePhone),
      child: Row(
        children: [
          const AppTag(text: 'SEGERA', tone: AppTagTone.info),
          const SizedBox(width: Spacing.controlGap),
          Expanded(
            child: Text(
              '$feature hadir di fase berikutnya.',
              style: AppTypography.body(),
            ),
          ),
        ],
      ),
    ),
  ),
);
