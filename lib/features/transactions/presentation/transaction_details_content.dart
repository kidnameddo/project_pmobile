import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/date_utils.dart';
import 'package:kasku/core/money_format.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_tag.dart';
import 'package:kasku/ui/widgets/app_icon_button.dart';
import 'package:kasku/ui/widgets/select_field.dart';
import 'package:kasku/ui/widgets/skeleton/busy_overlay.dart';
import 'package:kasku/ui/widgets/skeleton/panel_skeleton.dart';

class TransactionDetailsContent extends ConsumerStatefulWidget {
  const TransactionDetailsContent({
    super.key,
    required this.transaction,
    required this.onDelete,
    this.dismissOnBreakpointChange = false,
  });

  final Transaction transaction;
  final Future<void> Function() onDelete;
  final bool dismissOnBreakpointChange;

  @override
  ConsumerState<TransactionDetailsContent> createState() =>
      _TransactionDetailsContentState();
}

class _TransactionDetailsContentState
    extends ConsumerState<TransactionDetailsContent> {
  String? _errorMessage;
  bool? _phoneLayout;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isPhone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final previousLayout = _phoneLayout;
    _phoneLayout = isPhone;
    if (widget.dismissOnBreakpointChange &&
        previousLayout != null &&
        previousLayout != isPhone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    return BusyOverlay(
      skeleton: const Padding(
        padding: EdgeInsets.all(Spacing.pagePhone),
        child: PanelSkeleton(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(transaction.note, style: AppTypography.rowTitle()),
              ),
              AppIconButton(
                icon: LucideIcons.trash2,
                tooltip: 'Hapus catatan',
                onPressed: _delete,
              ),
            ],
          ),
          const SizedBox(height: Spacing.controlGap),
          AppTag(text: transaction.category.label),
          const SizedBox(height: Spacing.controlGap),
          Text(
            formatMoney(transaction.amountRp),
            style: AppTypography.amount(size: Spacing.fontAmountPanel),
          ),
          const SizedBox(height: Spacing.controlGap),
          Text(
            formatShortDate(transaction.createdAt),
            style: AppTypography.label(),
          ),
          const SizedBox(height: Spacing.controlGap),
          if (_errorMessage != null) ...[
            Text(_errorMessage!, style: AppTypography.body(color: Palette.red)),
            const SizedBox(height: Spacing.controlGap),
          ],
          SelectField(
            label: 'KATEGORI',
            value: transaction.category.label,
            options: Category.values.map((category) => category.label).toList(),
            onChanged: _updateCategory,
          ),
        ],
      ),
    );
  }

  Future<void> _delete() async {
    setState(() => _errorMessage = null);
    try {
      await widget.onDelete();
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'CATATAN GAGAL DIHAPUS: $error';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'CATATAN GAGAL DIHAPUS: $error';
      });
    }
  }

  Future<void> _updateCategory(String label) async {
    final category = categoryFromLabel(label);
    if (category == null || category == widget.transaction.category) return;

    setState(() => _errorMessage = null);
    try {
      await ref.read(operationControllerProvider).run(() async {
        await (await ref.read(categoryLearnerProvider.future))
            .updateTransactionCategory(widget.transaction, category);
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'KATEGORI GAGAL DIPERBARUI: $error';
      });
    }
  }
}
