import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';

class HairlineCell extends StatefulWidget {
  const HairlineCell({
    super.key,
    required this.child,
    this.onTap,
    this.tone = Palette.accent,
    this.border,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color tone;
  final Border? border;
  final EdgeInsetsGeometry? padding;

  @override
  State<HairlineCell> createState() => _HairlineCellState();
}

class _HairlineCellState extends State<HairlineCell> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = _hovered || _pressed;
    final currentBorder = widget.border ?? Border.all(color: Palette.line);
    final top = currentBorder.top.width == Spacing.zero
        ? currentBorder.top
        : BorderSide(
            color: highlighted ? widget.tone : currentBorder.top.color,
            width: highlighted ? Spacing.indicator : currentBorder.top.width,
          );
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: Spacing.animationFast.toInt());

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: duration,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: highlighted ? Palette.surfaceHover : Palette.surface,
            border: Border(
              top: top,
              right: currentBorder.right,
              bottom: currentBorder.bottom,
              left: currentBorder.left,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
