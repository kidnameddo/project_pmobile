import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/date_utils.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/presentation/transaction_actions.dart';
import 'package:kasku/features/transactions/presentation/transaction_detail_sheet.dart';
import 'package:kasku/features/transactions/presentation/selected_transaction_details.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/features/transactions/providers/history_transactions_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/data_table_view.dart';
import 'package:kasku/ui/widgets/transaction_row_data.dart';

class HistoryTableSection extends ConsumerWidget {
  const HistoryTableSection({
    super.key,
    required this.allTransactions,
    required this.filteredTransactions,
    required this.selectedId,
    required this.phone,
  });

  final List<Transaction> allTransactions;
  final List<Transaction> filteredTransactions;
  final String? selectedId;
  final bool phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (selectedId != null &&
        !filteredTransactions.any(
          (transaction) => transaction.id == selectedId,
        )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted ||
            ref.read(selectedTransactionIdProvider) != selectedId) {
          return;
        }
        final latest = ref.read(historyTransactionsProvider);
        final stillVisible = latest.when(
          data: (transactions) =>
              transactions.any((transaction) => transaction.id == selectedId),
          loading: () => true,
          error: (error, stackTrace) => true,
        );
        if (!stillVisible) {
          ref.read(selectedTransactionIdProvider.notifier).select(null);
        }
      });
    }

    return SingleChildScrollView(
      child: DataTableView(
        rows: [
          for (final transaction in filteredTransactions) _toRow(transaction),
        ],
        selectedId: selectedId,
        emptyMessage: allTransactions.isEmpty
            ? 'BELUM ADA CATATAN'
            : 'TIDAK ADA CATATAN SESUAI FILTER',
        onSelected: (id) {
          ref.read(selectedTransactionIdProvider.notifier).select(id);
          if (phone) {
            _showDetails(context, ref, id);
          } else if (MediaQuery.sizeOf(context).width < Breakpoints.wide) {
            final transaction = _findTransaction(id);
            if (transaction != null) {
              _showSidePanel(context, ref, transaction);
            }
          }
        },
      ),
    );
  }

  void _showDetails(BuildContext context, WidgetRef ref, String id) {
    final size = MediaQuery.sizeOf(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Palette.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      constraints: BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height * Spacing.detailSheetMaxHeightFactor,
      ),
      builder: (sheetContext) => TransactionDetailSheet(
        transactionId: id,
        onDelete: (transaction) async {
          await deleteTransactionPermanently(
            ref: ref,
            transaction: transaction,
            dismissDetails: () => Navigator.of(sheetContext).pop(),
          );
        },
      ),
    );
  }

  void _showSidePanel(
    BuildContext context,
    WidgetRef ref,
    Transaction transaction,
  ) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup detail transaksi',
      barrierColor: Palette.bg.withValues(alpha: 0.55),
      transitionDuration: Duration.zero,
      pageBuilder: (dialogContext, animation, secondaryAnimation) => Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: Palette.surface,
          child: Container(
            width: Spacing.rightPanelWidth,
            height: double.infinity,
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: Palette.line)),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Spacing.pageTablet),
                child: SelectedTransactionDetails(
                  transaction: transaction,
                  dismissOnBreakpointChange: true,
                  onDelete: (selectedTransaction) async {
                    await deleteTransactionPermanently(
                      ref: ref,
                      transaction: selectedTransaction,
                      dismissDetails: () => Navigator.of(dialogContext).pop(),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Transaction? _findTransaction(String id) {
    for (final transaction in allTransactions) {
      if (transaction.id == id) return transaction;
    }
    return null;
  }

  TransactionRowData _toRow(Transaction transaction) => TransactionRowData(
    id: transaction.id,
    date: formatShortDate(transaction.createdAt),
    note: transaction.note,
    category: transaction.category.label,
    amountRp: transaction.amountRp,
  );
}
