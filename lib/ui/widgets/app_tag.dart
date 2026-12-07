import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

enum AppTagTone { neutral, info, success, warning, danger }

class AppTag extends StatelessWidget {
  const AppTag({super.key, required this.text, this.tone = AppTagTone.neutral});

  final String text;
  final AppTagTone tone;

  Color get _color => switch (tone) {
    AppTagTone.neutral => Palette.muted,
    AppTagTone.info => Palette.accent,
    AppTagTone.success => Palette.green,
    AppTagTone.warning => Palette.amber,
    AppTagTone.danger => Palette.red,
  };

  @override
  Widget build(BuildContext context) {
    final color = _color;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.tagHorizontal,
        vertical: Spacing.tagVertical,
      ),
      decoration: BoxDecoration(
        color: tone == AppTagTone.neutral
            ? Palette.bg.withValues(alpha: 0)
            : color.withValues(alpha: 0.1),
        border: Border.all(
          color: tone == AppTagTone.neutral
              ? Palette.line
              : color.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.label(color: color),
      ),
    );
  }
}
