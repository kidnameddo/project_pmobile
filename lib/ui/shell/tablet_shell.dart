import 'package:material_ui/material_ui.dart';
import 'package:kasku/ui/shell/nav_destination.dart';
import 'package:kasku/ui/shell/right_panel.dart';
import 'package:kasku/ui/shell/side_nav.dart';
import 'package:kasku/ui/shell/top_bar.dart';

class TabletShell extends StatelessWidget {
  const TabletShell({
    super.key,
    required this.child,
    required this.selected,
    required this.onSelected,
    required this.wide,
    this.onAdd,
    required this.onSearch,
  });

  final Widget child;
  final AppDestination selected;
  final ValueChanged<AppDestination> onSelected;
  final bool wide;
  final VoidCallback? onAdd;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TopBar(onAdd: onAdd, onSearch: onSearch),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SideNav(selected: selected, onSelected: onSelected),
                Expanded(child: child),
                if (wide)
                  RightPanel(showSelection: selected == AppDestination.history),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
