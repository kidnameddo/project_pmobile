import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kasku/core/money_format.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_tag.dart';
import 'package:kasku/ui/widgets/key_value_row.dart';
import 'package:kasku/ui/widgets/usage_bar.dart';

class CategoryCell extends StatelessWidget {
  const CategoryCell({
    super.key,
    required this.name,
    required this.icon,
    required this.description,
    required this.usedRp,
    required this.budgetRp,
    required this.status,
    required this.statusTone,
    required this.usage,
    required this.dailyAverage,
    required this.lastSpent,
    this.onTap,
    this.onHistory,
  });

  final String name;
  final IconData icon;
  final String description;
  final int usedRp;
  final int budgetRp;
  final String status;
  final AppTagTone statusTone;
  final double usage;
  final String dailyAverage;
  final String lastSpent;
  final VoidCallback? onTap;
  final VoidCallback? onHistory;

  Color get _statusColor => switch (statusTone) {
    AppTagTone.neutral => Palette.muted,
    AppTagTone.info => Palette.accent,
    AppTagTone.success => Palette.green,
    AppTagTone.warning => Palette.amber,
    AppTagTone.danger => Palette.red,
  };

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final statusColor = _statusColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(phone ? Spacing.cellPhone : Spacing.cellTablet),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: AppTypography.label(),
                      children: [
                        const TextSpan(text: 'TERPAKAI '),
                        TextSpan(
                          text: formatMoney(usedRp),
                          style: AppTypography.label(color: Palette.muted),
                        ),
                        const TextSpan(text: '  →  '),
                        TextSpan(
                          text: formatMoney(budgetRp),
                          style: AppTypography.label(color: statusColor),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!phone)
                  GestureDetector(
                    onTap: onHistory ?? onTap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'RIWAYAT',
                          style: AppTypography.label(color: Palette.muted),
                        ),
                        const SizedBox(width: Spacing.controlGap),
                        const Icon(
                          LucideIcons.arrowUpRight,
                          size: Spacing.iconSmall,
                          color: Palette.muted,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Spacing.sectionGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: Spacing.categoryIconTile,
                  height: Spacing.categoryIconTile,
                  decoration: BoxDecoration(
                    border: Border.all(color: Palette.line),
                    color: Palette.surfaceHover,
                  ),
                  child: Icon(
                    icon,
                    size: Spacing.iconLarge,
                    color: Palette.text,
                  ),
                ),
                const SizedBox(width: Spacing.controlGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cellTitle(
                          size: phone
                              ? Spacing.fontPhoneCellTitle
                              : Spacing.fontCellTitle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.controlGap),
            Text(
              description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(color: Palette.muted),
            ),
            const SizedBox(height: Spacing.sectionGap),
            AppTag(text: status, tone: statusTone),
            const SizedBox(height: Spacing.controlGap),
            UsageBar(
              fraction: usage,
              tone: statusColor,
              label: '${(usage.clamp(0, 1) * 100).round()}%',
            ),
            if (!phone) ...[
              const SizedBox(height: Spacing.sectionGap),
              KeyValueRow(label: 'RATA-RATA/HARI', value: dailyAverage),
              KeyValueRow(label: 'TERAKHIR', value: lastSpent),
            ],
          ],
        ),
      ),
    );
  }
}
