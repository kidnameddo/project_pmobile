import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/presentation/entry_flow.dart';
import 'package:kasku/features/transactions/presentation/history_filter_bar.dart';
import 'package:kasku/features/transactions/presentation/history_filter_options.dart';
import 'package:kasku/features/transactions/presentation/history_table_section.dart';
import 'package:kasku/features/transactions/presentation/history_skeleton.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/providers/history_filter_provider.dart';
import 'package:kasku/features/transactions/providers/history_transactions_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/ui/widgets/error_state.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/section_heading.dart';
import 'package:kasku/ui/widgets/skeleton/busy_overlay.dart';

class HistoryContent extends ConsumerWidget {
  const HistoryContent({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allState = ref.watch(transactionsProvider);
    final filteredState = ref.watch(historyTransactionsProvider);
    final filter = ref.watch(historyFilterProvider);

    return allState.when(
      loading: () => const HistorySkeleton(),
      error: (error, stackTrace) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(transactionsProvider),
      ),
      data: (all) => filteredState.when(
        loading: () => const HistorySkeleton(),
        error: (error, stackTrace) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(transactionsProvider),
        ),
        data: (filtered) => BusyOverlay(
          loading: allState.isLoading || filteredState.isLoading,
          skeleton: const HistorySkeleton(),
          child: _loaded(context, ref, all, filtered, filter),
        ),
      ),
    );
  }

  Widget _loaded(
    BuildContext context,
    WidgetRef ref,
    List<Transaction> all,
    List<Transaction> filtered,
    HistoryFilter filter,
  ) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final months = buildHistoryMonthOptions(all);

    return Padding(
      padding: EdgeInsets.all(phone ? Spacing.pagePhone : Spacing.pageTablet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phone)
            const SectionHeading(title: 'RIWAYAT')
          else
            Row(
              children: [
                const Expanded(child: SectionHeading(title: 'RIWAYAT')),
                AppButton(
                  label: 'CATAT',
                  variant: AppButtonVariant.solid,
                  leadingIcon: LucideIcons.plus,
                  onPressed: () => showEntryPanel(context),
                ),
              ],
            ),
          HistoryFilterBar(
            categoryValue: filter.category?.label ?? 'SEMUA KATEGORI',
            monthValue: historyMonthLabel(filter.month, months),
            monthOptions: months,
            controller: searchController,
            focusNode: searchFocusNode,
            onCategoryChanged: (label) => ref
                .read(historyFilterProvider.notifier)
                .setCategory(categoryFromHistoryLabel(label)),
            onMonthChanged: (label) => ref
                .read(historyFilterProvider.notifier)
                .setMonth(historyMonthFromLabel(label, months)),
            onQueryChanged: ref.read(historyFilterProvider.notifier).setQuery,
          ),
          const SizedBox(height: Spacing.sectionGap),
          Expanded(
            child: HistoryTableSection(
              allTransactions: all,
              filteredTransactions: filtered,
              selectedId: ref.watch(selectedTransactionIdProvider),
              phone: phone,
            ),
          ),
        ],
      ),
    );
  }
}
