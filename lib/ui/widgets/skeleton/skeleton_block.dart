import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/skeleton/skeleton_pulse.dart';

class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({super.key, required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final pulse = SkeletonPulseScope.maybeOf(context);
    final animation = pulse?.animation;
    if (pulse == null || pulse.animationsDisabled || animation == null) {
      return _block(Palette.surfaceHover);
    }
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => _block(
        Color.lerp(Palette.surfaceHover, Palette.line, animation.value) ??
            Palette.surfaceHover,
      ),
    );
  }

  Widget _block(Color color) => Container(
    width: width ?? Spacing.skeletonDefaultBlockWidth,
    height: height,
    color: color,
  );
}
