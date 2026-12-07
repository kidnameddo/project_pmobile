import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/presentation/entry_flow.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/ui/shell/nav_destination.dart';
import 'package:kasku/ui/shell/phone_shell.dart';
import 'package:kasku/ui/shell/tablet_shell.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final path = GoRouterState.of(context).uri.path;
    final selected = AppDestination.values.firstWhere(
      (destination) => destination.route == path,
      orElse: () => AppDestination.home,
    );

    void onDestinationSelected(AppDestination destination) {
      context.go(destination.route);
    }

    void openEntryPanel() => showEntryPanel(context);

    void openHistorySearch() => context.go('/riwayat?focusSearch=true');

    if (width < Breakpoints.phone) {
      return PhoneShell(
        selected: selected,
        onSelected: onDestinationSelected,
        onAdd: openEntryPanel,
        onSearch: openHistorySearch,
        child: child,
      );
    }

    return TabletShell(
      selected: selected,
      onSelected: onDestinationSelected,
      wide: width >= Breakpoints.wide,
      onAdd: openEntryPanel,
      onSearch: openHistorySearch,
      child: child,
    );
  }
}
