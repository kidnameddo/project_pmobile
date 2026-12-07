import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/presentation/transaction_actions.dart';
import 'package:kasku/features/transactions/presentation/selected_transaction_details.dart';
import 'package:kasku/features/transactions/providers/history_transactions_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ui/widgets/empty_state.dart';
import 'package:kasku/ui/widgets/error_state.dart';
import 'package:kasku/ui/widgets/skeleton/panel_skeleton.dart';

class TransactionSelectionPanel extends ConsumerWidget {
  const TransactionSelectionPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedTransactionIdProvider);
    final transactionsState = ref.watch(historyTransactionsProvider);

    return transactionsState.when(
      loading: () => const PanelSkeleton(),
      error: (error, stackTrace) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(transactionsProvider),
      ),
      data: (transactions) {
        final transaction = _findTransaction(transactions, selectedId);
        return transaction == null
            ? const EmptyState(
                title: 'PILIH CATATAN',
                icon: LucideIcons.receiptText,
              )
            : SelectedTransactionDetails(
                transaction: transaction,
                onDelete: (selectedTransaction) => deleteTransactionPermanently(
                  ref: ref,
                  transaction: selectedTransaction,
                ),
              );
      },
    );
  }

  Transaction? _findTransaction(List<Transaction> transactions, String? id) {
    for (final transaction in transactions) {
      if (transaction.id == id) return transaction;
    }
    return null;
  }
}
