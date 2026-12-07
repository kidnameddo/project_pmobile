import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

enum AppButtonVariant { solid, outline }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.outline,
    this.leadingIcon,
    this.trailingIcon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool expanded;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final solid = widget.variant == AppButtonVariant.solid;
    final background = !enabled
        ? Palette.bg.withValues(alpha: 0)
        : solid
        ? Palette.text
        : (_hovered || _pressed
              ? Palette.surfaceHover
              : Palette.bg.withValues(alpha: 0));
    final foreground = !enabled
        ? Palette.faint
        : solid
        ? Palette.bg
        : Palette.text;
    final borderColor = !enabled
        ? Palette.line
        : (_hovered || _pressed ? Palette.lineStrong : Palette.line);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: Spacing.animationFast.toInt());
    final height = phone
        ? Spacing.phoneControlHeight
        : Spacing.tabletControlHeight;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: phone ? Spacing.phoneTapTarget : height,
      ),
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
            widthFactor: widget.expanded ? null : 1,
            child: Semantics(
              button: true,
              enabled: enabled,
              child: AnimatedContainer(
                duration: duration,
                height: height,
                width: widget.expanded ? double.infinity : null,
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.buttonHorizontal,
                ),
                decoration: BoxDecoration(
                  color: background,
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisSize: widget.expanded
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.leadingIcon != null) ...[
                      Icon(
                        widget.leadingIcon,
                        size: Spacing.iconSmall,
                        color: foreground,
                      ),
                      const SizedBox(width: Spacing.controlGap),
                    ],
                    Text(
                      widget.label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.button(color: foreground),
                    ),
                    if (widget.trailingIcon != null) ...[
                      const SizedBox(width: Spacing.controlGap),
                      Icon(
                        widget.trailingIcon,
                        size: Spacing.iconSmall,
                        color: foreground,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
