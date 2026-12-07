import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';

class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: Spacing.animationFast.toInt());
    final foreground = enabled ? Palette.text : Palette.faint;
    final fill = _hovered || _pressed
        ? Palette.surfaceHover
        : Palette.bg.withValues(alpha: 0);

    return SizedBox(
      width: phone ? Spacing.phoneTapTarget : Spacing.iconButtonSize,
      height: phone ? Spacing.phoneTapTarget : Spacing.iconButtonSize,
      child: MouseRegion(
        onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
        onExit: enabled
            ? (_) => setState(() {
                _hovered = false;
                _pressed = false;
              })
            : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          child: Center(
            child: Tooltip(
              message: widget.tooltip,
              child: Semantics(
                button: true,
                enabled: enabled,
                label: widget.tooltip,
                child: AnimatedContainer(
                  duration: duration,
                  width: Spacing.iconButtonSize,
                  height: Spacing.iconButtonSize,
                  decoration: BoxDecoration(
                    color: fill,
                    border: Border.all(
                      color: _hovered || _pressed
                          ? Palette.lineStrong
                          : Palette.line,
                    ),
                  ),
                  child: Icon(
                    widget.icon,
                    size: Spacing.iconSmall,
                    color: foreground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
