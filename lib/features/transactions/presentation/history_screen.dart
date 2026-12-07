import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/transactions/presentation/history_content.dart';
import 'package:kasku/features/transactions/providers/history_filter_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ml/category.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({
    super.key,
    this.initialCategory,
    this.initialSelectedId,
    this.focusSearch = false,
  });

  final Category? initialCategory;
  final String? initialSelectedId;
  final bool focusSearch;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _applyInitialFilters();
    _focusSearchIfRequested();
  }

  @override
  void didUpdateWidget(covariant HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory) {
      _scheduleInitialFilters();
    }
    if (widget.initialSelectedId != oldWidget.initialSelectedId) {
      _scheduleSelectedTransaction();
    }
    if (widget.focusSearch && !oldWidget.focusSearch) {
      _focusSearchIfRequested();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HistoryContent(
    searchController: _searchController,
    searchFocusNode: _searchFocusNode,
  );

  void _applyInitialFilters() {
    _scheduleInitialFilters();
    _scheduleSelectedTransaction();
  }

  void _scheduleInitialFilters() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final filter = ref.read(historyFilterProvider.notifier);
      filter.clear();
      filter.setCategory(widget.initialCategory);
    });
  }

  void _scheduleSelectedTransaction() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(selectedTransactionIdProvider.notifier)
          .select(widget.initialSelectedId);
    });
  }

  void _focusSearchIfRequested() {
    if (!widget.focusSearch) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }
}
