import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/presentation/transaction_details_content.dart';
import 'package:kasku/features/transactions/providers/history_transactions_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/empty_state.dart';
import 'package:kasku/ui/widgets/error_state.dart';
import 'package:kasku/ui/widgets/skeleton/panel_skeleton.dart';

class TransactionDetailSheet extends ConsumerWidget {
  const TransactionDetailSheet({
    super.key,
    required this.transactionId,
    required this.onDelete,
  });

  final String transactionId;
  final Future<void> Function(Transaction) onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsState = ref.watch(historyTransactionsProvider);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.sizeOf(context).height *
            Spacing.detailSheetMaxHeightFactor,
      ),
      child: SizedBox(
        width: double.infinity,
        child: SafeArea(
          child: ListView(
            primary: false,
            shrinkWrap: true,
            padding: const EdgeInsets.all(Spacing.pagePhone),
            children: [
              transactionsState.when(
                loading: () => const PanelSkeleton(),
                error: (error, stackTrace) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(transactionsProvider),
                ),
                data: (transactions) {
                  final transaction = _findTransaction(transactions);
                  return transaction == null
                      ? const EmptyState(title: 'PILIH CATATAN')
                      : TransactionDetailsContent(
                          transaction: transaction,
                          onDelete: () => onDelete(transaction),
                          dismissOnBreakpointChange: true,
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Transaction? _findTransaction(List<Transaction> transactions) {
    for (final transaction in transactions) {
      if (transaction.id == transactionId) return transaction;
    }
    return null;
  }
}
