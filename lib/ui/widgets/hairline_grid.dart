import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/ui/widgets/hairline_cell.dart';

class HairlineGrid extends StatelessWidget {
  const HairlineGrid({
    super.key,
    required this.children,
    this.phoneColumns = 1,
    this.tabletColumns = 3,
    this.wideColumns = 4,
  });

  final List<Widget> children;
  final int phoneColumns;
  final int tabletColumns;
  final int wideColumns;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= Breakpoints.wide
            ? wideColumns
            : constraints.maxWidth >= Breakpoints.phone
            ? tabletColumns
            : phoneColumns;
        final rows = <Widget>[];

        for (var start = 0; start < children.length; start += columns) {
          final rowIndex = start ~/ columns;
          if (columns == 1) {
            rows.add(
              HairlineCell(
                border: Border(
                  top: rowIndex == 0
                      ? const BorderSide(color: Palette.line)
                      : BorderSide.none,
                  right: const BorderSide(color: Palette.line),
                  bottom: const BorderSide(color: Palette.line),
                  left: const BorderSide(color: Palette.line),
                ),
                child: children[start],
              ),
            );
            continue;
          }

          final cells = <Widget>[];
          for (var column = 0; column < columns; column++) {
            final itemIndex = start + column;
            if (itemIndex >= children.length) {
              cells.add(const Expanded(child: SizedBox.shrink()));
              continue;
            }
            cells.add(
              Expanded(
                child: HairlineCell(
                  border: Border(
                    top: rowIndex == 0
                        ? const BorderSide(color: Palette.line)
                        : BorderSide.none,
                    right: const BorderSide(color: Palette.line),
                    bottom: const BorderSide(color: Palette.line),
                    left: column == 0
                        ? const BorderSide(color: Palette.line)
                        : BorderSide.none,
                  ),
                  child: children[itemIndex],
                ),
              ),
            );
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cells,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
