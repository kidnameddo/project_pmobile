import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

class StatCell extends StatelessWidget {
  const StatCell({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.tone = Palette.accent,
  });

  final String label;
  final String value;
  final String? delta;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;

    return Padding(
      padding: EdgeInsets.all(phone ? Spacing.cellPhone : Spacing.cellTablet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label(),
          ),
          const SizedBox(height: Spacing.usageBar - Spacing.hairline),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: AppTypography.amount(size: Spacing.fontAmountKpi),
              ),
            ),
          ),
          if (delta case final deltaText?) ...[
            const SizedBox(height: Spacing.usageBar),
            Text(
              deltaText,
              softWrap: true,
              style: AppTypography.mono(size: Spacing.fontMonoTag, color: tone),
            ),
          ],
        ],
      ),
    );
  }
}
