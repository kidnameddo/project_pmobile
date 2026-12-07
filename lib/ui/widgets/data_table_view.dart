import 'package:material_ui/material_ui.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/data_table_header.dart';
import 'package:kasku/ui/widgets/transaction_row_data.dart';
import 'package:kasku/ui/widgets/transaction_table_row.dart';

class DataTableView extends StatelessWidget {
  const DataTableView({
    super.key,
    required this.rows,
    this.selectedId,
    this.onSelected,
    this.emptyMessage = 'BELUM ADA CATATAN',
  });

  final List<TransactionRowData> rows;
  final String? selectedId;
  final ValueChanged<String>? onSelected;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(Spacing.cellPhone),
        decoration: BoxDecoration(border: Border.all(color: Palette.line)),
        child: Text(emptyMessage, style: AppTypography.label()),
      );
    }

    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final rowHeight = phone
        ? Spacing.phoneTableRowHeight
        : Spacing.tableRowHeight;
    final listHeight = (rows.length * rowHeight)
        .clamp(rowHeight, Spacing.tableMaxHeight)
        .toDouble();

    return Container(
      height: phone ? listHeight : listHeight + Spacing.tableHeaderHeight,
      decoration: BoxDecoration(border: Border.all(color: Palette.line)),
      child: Column(
        children: [
          if (!phone) const DataTableHeader(),
          Expanded(
            child: ListView.builder(
              primary: false,
              itemCount: rows.length,
              itemExtent: rowHeight,
              itemBuilder: (context, index) {
                final row = rows[index];
                return TransactionTableRow(
                  transaction: row,
                  phone: phone,
                  selected: selectedId == row.id,
                  onSelected: onSelected,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
