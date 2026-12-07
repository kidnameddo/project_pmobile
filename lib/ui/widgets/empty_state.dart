import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_tag.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.title = 'SEGERA',
    this.message,
    this.icon = LucideIcons.layers,
    this.showComingSoon = false,
  });

  final String title;
  final String? message;
  final IconData icon;
  final bool showComingSoon;

  @override
  Widget build(BuildContext context) {
    final messageText = message;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.pagePhone),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: Spacing.iconLarge, color: Palette.muted),
            const SizedBox(height: Spacing.controlGap),
            Text(title, style: AppTypography.sectionTitle()),
            if (messageText != null) ...[
              const SizedBox(height: Spacing.controlGap),
              Text(
                messageText,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: Palette.muted),
              ),
            ],
            if (showComingSoon) ...[
              const SizedBox(height: Spacing.controlGap),
              const AppTag(text: 'SEGERA', tone: AppTagTone.info),
            ],
          ],
        ),
      ),
    );
  }
}
