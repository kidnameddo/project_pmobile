import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/money_format.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_tag.dart';
import 'package:kasku/ui/widgets/transaction_row_data.dart';

class TransactionTableRow extends StatelessWidget {
  const TransactionTableRow({
    super.key,
    required this.transaction,
    required this.phone,
    required this.selected,
    this.onSelected,
  });

  final TransactionRowData transaction;
  final bool phone;
  final bool selected;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) => _row();

  Widget _row() => MouseRegion(
    cursor: onSelected == null ? MouseCursor.defer : SystemMouseCursors.click,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSelected == null ? null : () => onSelected!(transaction.id),
      child: Container(
        height: phone ? Spacing.phoneTableRowHeight : Spacing.tableRowHeight,
        padding: EdgeInsets.symmetric(
          horizontal: phone ? Spacing.cellPhone : Spacing.cellTablet,
        ),
        decoration: BoxDecoration(
          color: selected ? Palette.surfaceHover : Palette.surface,
          border: Border(
            bottom: const BorderSide(color: Palette.line),
            left: selected
                ? const BorderSide(
                    color: Palette.accent,
                    width: Spacing.indicator,
                  )
                : BorderSide.none,
          ),
        ),
        child: phone ? _phoneRow() : _tabletRow(),
      ),
    ),
  );

  Widget _tabletRow() => Row(
    children: [
      Expanded(
        flex: 2,
        child: Text(
          transaction.date,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.mono(
            size: Spacing.fontMonoDefault,
            color: Palette.muted,
          ),
        ),
      ),
      Expanded(
        flex: 5,
        child: Text(
          transaction.note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.rowTitle(),
        ),
      ),
      Expanded(
        flex: 2,
        child: Align(
          alignment: Alignment.centerLeft,
          child: AppTag(text: transaction.category),
        ),
      ),
      Expanded(
        flex: 2,
        child: Text(
          formatMoney(transaction.amountRp),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: AppTypography.amount(),
        ),
      ),
    ],
  );

  Widget _phoneRow() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              transaction.note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.rowTitle(),
            ),
          ),
          const SizedBox(width: Spacing.controlGap),
          Text(
            formatMoney(transaction.amountRp),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.amount(),
          ),
        ],
      ),
      const SizedBox(height: Spacing.controlGap),
      Row(
        children: [
          Expanded(
            child: Text(
              transaction.date,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.mono(
                size: Spacing.fontMonoTag,
                color: Palette.muted,
              ),
            ),
          ),
          AppTag(text: transaction.category),
        ],
      ),
    ],
  );
}
