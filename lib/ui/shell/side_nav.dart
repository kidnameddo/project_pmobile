import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/shell/nav_destination.dart';

class SideNav extends StatelessWidget {
  const SideNav({super.key, required this.selected, required this.onSelected});

  final AppDestination selected;
  final ValueChanged<AppDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    final width = wide ? Spacing.sideNavWideWidth : Spacing.sideNavRailWidth;

    return Container(
      width: width,
      decoration: const BoxDecoration(
        color: Palette.surface,
        border: Border(right: BorderSide(color: Palette.line)),
      ),
      child: Column(
        children: [
          const SizedBox(height: Spacing.controlGap),
          for (final destination in AppDestination.values)
            _SideNavItem(
              destination: destination,
              selected: selected == destination,
              wide: wide,
              onTap: () => onSelected(destination),
            ),
        ],
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.destination,
    required this.selected,
    required this.wide,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Palette.text : Palette.muted;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: Spacing.topBarHeight,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.controlGap),
        decoration: BoxDecoration(
          color: selected
              ? Palette.surfaceHover
              : Palette.bg.withValues(alpha: 0),
          border: Border(
            left: BorderSide(
              color: selected
                  ? Palette.accent
                  : Palette.bg.withValues(alpha: 0),
              width: Spacing.indicator,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: wide
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          children: [
            Icon(destination.icon, size: Spacing.iconMedium, color: color),
            if (wide) ...[
              const SizedBox(width: Spacing.controlGap),
              Expanded(
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: color),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
