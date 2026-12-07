import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_button.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Spacing.pagePhone),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.circleAlert,
            size: Spacing.iconLarge,
            color: Palette.red,
          ),
          const SizedBox(height: Spacing.controlGap),
          Text('DATA GAGAL DIMUAT', style: AppTypography.sectionTitle()),
          const SizedBox(height: Spacing.controlGap),
          Text(
            error.toString(),
            textAlign: TextAlign.center,
            style: AppTypography.body(color: Palette.muted),
          ),
          const SizedBox(height: Spacing.sectionGap),
          AppButton(
            label: 'COBA LAGI',
            variant: AppButtonVariant.outline,
            onPressed: onRetry,
          ),
        ],
      ),
    ),
  );
}
