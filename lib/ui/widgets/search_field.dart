import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.hintText = 'CARI CATATAN',
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final String hintText;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;

    return SizedBox(
      height: phone ? Spacing.phoneTapTarget : Spacing.tabletControlHeight,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        autofocus: autofocus,
        style: AppTypography.mono(size: Spacing.fontMonoDefault),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTypography.mono(
            size: Spacing.fontMonoDefault,
            color: Palette.muted,
          ),
          prefixIcon: const Icon(
            LucideIcons.search,
            size: Spacing.iconSmall,
            color: Palette.muted,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: Spacing.iconLarge,
            minHeight: Spacing.iconLarge,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: Spacing.controlGap,
          ),
          filled: true,
          fillColor: Palette.surface,
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: Palette.line),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: Palette.lineStrong),
          ),
        ),
      ),
    );
  }
}
