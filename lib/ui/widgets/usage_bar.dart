import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

class UsageBar extends StatelessWidget {
  const UsageBar({
    super.key,
    required this.fraction,
    this.tone = Palette.accent,
    this.label,
  });

  final double fraction;
  final Color tone;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final safeFraction = fraction.clamp(0.0, 1.0);
    final labelText = label;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: Spacing.animationUsage.toInt());

    return Row(
      children: [
        Expanded(
          child: ClipRect(
            child: SizedBox(
              height: Spacing.usageBar,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Palette.line),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: safeFraction),
                      duration: duration,
                      builder: (context, value, child) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: value,
                        child: child,
                      ),
                      child: ColoredBox(color: tone),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (labelText != null) ...[
          const SizedBox(width: Spacing.controlGap),
          Text(labelText, style: AppTypography.label(color: tone)),
        ],
      ],
    );
  }
}
