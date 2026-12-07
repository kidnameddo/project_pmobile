import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/providers/history_transactions_provider.dart';
import 'package:kasku/features/transactions/presentation/transaction_details_content.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ui/widgets/empty_state.dart';
import 'package:kasku/ui/widgets/error_state.dart';
import 'package:kasku/ui/widgets/skeleton/panel_skeleton.dart';

class SelectedTransactionDetails extends ConsumerWidget {
  const SelectedTransactionDetails({
    super.key,
    required this.transaction,
    required this.onDelete,
    this.dismissOnBreakpointChange = false,
  });

  final Transaction transaction;
  final Future<void> Function(Transaction) onDelete;
  final bool dismissOnBreakpointChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(selectedTransactionIdProvider) != transaction.id) {
      return const EmptyState(
        title: 'PILIH CATATAN',
        icon: LucideIcons.receiptText,
      );
    }

    return ref
        .watch(historyTransactionsProvider)
        .when(
          loading: () => const PanelSkeleton(),
          error: (error, stackTrace) => ErrorState(
            error: error,
            onRetry: () => ref.invalidate(transactionsProvider),
          ),
          data: (visibleTransactions) {
            final visibleTransaction = _findTransaction(visibleTransactions);
            if (visibleTransaction == null) {
              return const EmptyState(
                title: 'PILIH CATATAN',
                icon: LucideIcons.receiptText,
              );
            }

            return TransactionDetailsContent(
              transaction: visibleTransaction,
              onDelete: () => onDelete(visibleTransaction),
              dismissOnBreakpointChange: dismissOnBreakpointChange,
            );
          },
        );
  }

  Transaction? _findTransaction(List<Transaction> visibleTransactions) {
    for (final item in visibleTransactions) {
      if (item.id == transaction.id) return item;
    }
    return null;
  }
}
