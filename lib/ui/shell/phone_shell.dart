import 'package:material_ui/material_ui.dart';
import 'package:kasku/ui/shell/bottom_tab_bar.dart';
import 'package:kasku/ui/shell/nav_destination.dart';
import 'package:kasku/ui/shell/top_bar.dart';

class PhoneShell extends StatelessWidget {
  const PhoneShell({
    super.key,
    required this.child,
    required this.selected,
    required this.onSelected,
    this.onAdd,
    required this.onSearch,
  });

  final Widget child;
  final AppDestination selected;
  final ValueChanged<AppDestination> onSelected;
  final VoidCallback? onAdd;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TopBar(onAdd: onAdd, onSearch: onSearch),
          Expanded(child: child),
          BottomTabBar(selected: selected, onSelected: onSelected),
        ],
      ),
    );
  }
}
