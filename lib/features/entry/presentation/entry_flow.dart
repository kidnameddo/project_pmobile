import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/presentation/entry_screen.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';

void showEntryPanel(BuildContext context) {
  if (MediaQuery.sizeOf(context).width < Breakpoints.phone) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Palette.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height,
        child: const EntryScreen(),
      ),
    );
    return;
  }

  showGeneralDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: 'Tutup catat pengeluaran',
    barrierColor: Palette.bg.withValues(alpha: 0.55),
    transitionDuration: Duration.zero,
    pageBuilder: (context, animation, secondaryAnimation) => Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: Palette.surface,
        child: Container(
          width: Spacing.entryPanelWidth,
          height: double.infinity,
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: Palette.line)),
          ),
          child: const SafeArea(child: EntryScreen()),
        ),
      ),
    ),
  );
}
