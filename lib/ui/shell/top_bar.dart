import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/app_icon_button.dart';
import 'package:kasku/ui/widgets/app_wordmark.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.onAdd, required this.onSearch});

  final VoidCallback? onAdd;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;

    return Container(
      height: Spacing.topBarHeight,
      decoration: const BoxDecoration(
        color: Palette.surface,
        border: Border(bottom: BorderSide(color: Palette.line)),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.pagePhone),
            child: const AppWordmark(),
          ),
          const Spacer(),
          if (phone)
            Padding(
              padding: const EdgeInsets.only(right: Spacing.controlGap),
              child: AppButton(
                label: 'CATAT',
                variant: AppButtonVariant.solid,
                leadingIcon: LucideIcons.plus,
                onPressed: onAdd,
              ),
            )
          else ...[
            _TopBarAction(
              icon: LucideIcons.search,
              tooltip: 'Cari',
              onPressed: onSearch,
            ),
          ],
        ],
      ),
    );
  }
}

class _TopBarAction extends StatelessWidget {
  const _TopBarAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Spacing.topBarHeight,
      height: Spacing.topBarHeight,
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: Palette.line)),
      ),
      child: Center(
        child: AppIconButton(
          icon: icon,
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
