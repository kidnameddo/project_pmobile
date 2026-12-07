import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/app_icon_button.dart';
import 'package:kasku/ui/widgets/app_tag.dart';

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.tone,
    required this.tag,
    required this.message,
    this.linkLabel,
    this.action,
    this.actionLabel,
    this.onClose,
  });

  final AppTagTone tone;
  final String tag;
  final String message;
  final String? linkLabel;
  final VoidCallback? action;
  final String? actionLabel;
  final VoidCallback? onClose;

  Color get _toneColor => switch (tone) {
    AppTagTone.neutral => Palette.muted,
    AppTagTone.info => Palette.accent,
    AppTagTone.success => Palette.green,
    AppTagTone.warning => Palette.amber,
    AppTagTone.danger => Palette.red,
  };

  @override
  Widget build(BuildContext context) {
    final color = _toneColor;
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final bannerLink = linkLabel;
    final buttonLabel = actionLabel;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: phone ? Spacing.cellPhone : Spacing.cellTablet,
        vertical: Spacing.controlGap,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          AppTag(text: tag, tone: tone),
          const SizedBox(width: Spacing.controlGap),
          Expanded(
            child: Text(
              message,
              maxLines: phone ? 2 : 1,
              overflow: TextOverflow.clip,
              style: AppTypography.body(color: Palette.text),
            ),
          ),
          if (bannerLink != null) ...[
            const SizedBox(width: Spacing.controlGap),
            Text(
              bannerLink.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label(),
            ),
            const SizedBox(width: Spacing.controlGap),
            const Icon(
              LucideIcons.arrowUpRight,
              size: Spacing.iconSmall,
              color: Palette.muted,
            ),
          ],
          if (action != null && buttonLabel != null) ...[
            const SizedBox(width: Spacing.controlGap),
            AppButton(
              label: buttonLabel,
              variant: AppButtonVariant.solid,
              onPressed: action,
            ),
          ],
          if (onClose != null) ...[
            const SizedBox(width: Spacing.controlGap),
            AppIconButton(
              icon: LucideIcons.x,
              tooltip: 'Tutup',
              onPressed: onClose,
            ),
          ],
        ],
      ),
    );
  }
}
