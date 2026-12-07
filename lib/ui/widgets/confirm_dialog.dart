import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_button.dart';

Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) => showDialog<bool>(
  context: context,
  builder: (context) => Dialog(
    backgroundColor: Palette.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    child: Container(
      padding: const EdgeInsets.all(Spacing.cellPhone),
      decoration: BoxDecoration(border: Border.all(color: Palette.line)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.label()),
          const SizedBox(height: Spacing.controlGap),
          Text(message, style: AppTypography.body(color: Palette.muted)),
          const SizedBox(height: Spacing.sectionGap),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: confirmLabel,
                  variant: AppButtonVariant.solid,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
              const SizedBox(width: Spacing.controlGap),
              Expanded(
                child: AppButton(
                  label: 'BATAL',
                  variant: AppButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ),
);
