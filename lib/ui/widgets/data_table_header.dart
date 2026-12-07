import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';

class DataTableHeader extends StatelessWidget {
  const DataTableHeader({super.key});

  @override
  Widget build(BuildContext context) => Container(
    height: Spacing.tableHeaderHeight,
    padding: const EdgeInsets.symmetric(horizontal: Spacing.cellTablet),
    decoration: const BoxDecoration(
      color: Palette.surface,
      border: Border(bottom: BorderSide(color: Palette.line)),
    ),
    child: Row(
      children: [
        Expanded(flex: 2, child: _label('TANGGAL')),
        Expanded(flex: 5, child: _label('CATATAN')),
        Expanded(flex: 2, child: _label('KATEGORI')),
        Expanded(
          flex: 2,
          child: Align(
            alignment: Alignment.centerRight,
            child: _label('NOMINAL'),
          ),
        ),
      ],
    ),
  );

  Widget _label(String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.label(),
  );
}
