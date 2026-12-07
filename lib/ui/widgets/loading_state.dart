import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: Spacing.iconLarge,
          height: Spacing.iconLarge,
          child: CircularProgressIndicator(
            strokeWidth: Spacing.hairline,
            color: Palette.accent,
          ),
        ),
        const SizedBox(height: Spacing.controlGap),
        Text('MEMUAT DATA LOKAL', style: AppTypography.label()),
      ],
    ),
  );
}
