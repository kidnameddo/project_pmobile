import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/date_utils.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/data_table_view.dart';
import 'package:kasku/ui/widgets/section_heading.dart';
import 'package:kasku/ui/widgets/transaction_row_data.dart';

class HomeLatestTransactions extends StatelessWidget {
  const HomeLatestTransactions({
    super.key,
    required this.transactions,
    required this.onShowAll,
    required this.onSelected,
  });

  final List<Transaction> transactions;
  final VoidCallback onShowAll;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Expanded(child: SectionHeading(title: 'CATATAN TERBARU')),
          GestureDetector(
            onTap: onShowAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.controlGap),
              child: Text(
                'LIHAT SEMUA  →',
                style: AppTypography.label(color: Palette.muted),
              ),
            ),
          ),
        ],
      ),
      DataTableView(
        rows: [
          for (final transaction in transactions)
            TransactionRowData(
              id: transaction.id,
              date: formatShortDate(transaction.createdAt),
              note: transaction.note,
              category: transaction.category.label,
              amountRp: transaction.amountRp,
            ),
        ],
        onSelected: onSelected,
      ),
    ],
  );
}
