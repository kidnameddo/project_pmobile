import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/domain/entry_analyzer.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/features/entry/providers/entry_analyzer_provider.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/ml/category.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/app_icon_button.dart';
import 'package:kasku/ui/widgets/app_tag.dart';

class EntryScreen extends ConsumerStatefulWidget {
  const EntryScreen({super.key});

  @override
  ConsumerState<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends ConsumerState<EntryScreen> {
  late final TextEditingController _inputController;
  List<AnalyzedEntry> _entries = const [];
  List<Category> _initialCategories = const [];
  final Set<int> _invalidAmounts = {};
  String? _errorMessage;
  bool? _phoneLayout;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isPhone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final previousLayout = _phoneLayout;
    _phoneLayout = isPhone;
    if (previousLayout != null && previousLayout != isPhone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final errorMessage = _errorMessage;
    final analyzerState = ref.watch(entryAnalyzerProvider);
    final isBusy = ref.watch(isBusyProvider);
    ref.listen(entryAnalyzerProvider, (previous, next) {
      next.when(
        data: (analyzer) {
          if (_inputController.text.isNotEmpty) {
            _analyze(_inputController.text, analyzer);
          }
        },
        loading: () {},
        error: (error, stackTrace) {
          if (!mounted) return;
          setState(() {
            _errorMessage = 'ANALISIS GAGAL: $error';
          });
        },
      );
    });
    return Column(
      children: [
        Container(
          height: Spacing.topBarHeight,
          padding: const EdgeInsets.only(left: Spacing.pagePhone),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Palette.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text('CATAT PENGELUARAN', style: AppTypography.label()),
              ),
              AppIconButton(
                icon: LucideIcons.x,
                tooltip: 'Tutup',
                onPressed: _close,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.pagePhone),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('TULIS PENGELUARAN', style: AppTypography.label()),
                const SizedBox(height: Spacing.controlGap),
                TextField(
                  key: const Key('entry-input'),
                  controller: _inputController,
                  minLines: 3,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  style: AppTypography.mono(),
                  decoration: _decoration('geprek + es teh 18rb'),
                  onChanged: (input) => analyzerState.when(
                    data: (analyzer) => _analyze(input, analyzer),
                    loading: () => setState(() {
                      _errorMessage = 'MODEL SEDANG DISIAPKAN';
                    }),
                    error: (error, stackTrace) => setState(() {
                      _errorMessage = 'ANALISIS GAGAL: $error';
                    }),
                  ),
                ),
                const SizedBox(height: Spacing.sectionGap),
                analyzerState.when(
                  data: (_) => _entries.isEmpty
                      ? Text(
                          'NOMINALNYA MANA?',
                          style: AppTypography.label(color: Palette.amber),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('PRATINJAU', style: AppTypography.label()),
                            const SizedBox(height: Spacing.controlGap),
                            for (
                              var index = 0;
                              index < _entries.length;
                              index++
                            )
                              EntryPreviewRow(
                                key: ValueKey('entry-$index'),
                                index: index,
                                entry: _entries[index],
                                onChanged: (entry) =>
                                    _updateEntry(index, entry),
                                onAmountValidityChanged: (valid) =>
                                    _setAmountValidity(index, valid),
                                onCategoryChanged: (category) => _updateEntry(
                                  index,
                                  _entries[index].copyWith(category: category),
                                ),
                              ),
                          ],
                        ),
                  loading: () => Text(
                    'MODEL SEDANG DISIAPKAN',
                    style: AppTypography.label(color: Palette.muted),
                  ),
                  error: (error, stackTrace) => Text(
                    'ANALISIS GAGAL: $error',
                    style: AppTypography.body(color: Palette.red),
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: Spacing.sectionGap),
                  Text(
                    errorMessage,
                    style: AppTypography.body(color: Palette.red),
                  ),
                ],
                const SizedBox(height: Spacing.sectionGap),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'SIMPAN',
                        variant: AppButtonVariant.solid,
                        onPressed: _canSave && !isBusy ? _save : null,
                      ),
                    ),
                    const SizedBox(width: Spacing.controlGap),
                    Expanded(
                      child: AppButton(
                        label: 'BATAL',
                        variant: AppButtonVariant.outline,
                        onPressed: isBusy ? null : _close,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool get _canSave => _entries.isNotEmpty && _invalidAmounts.isEmpty;

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: AppTypography.mono(color: Palette.faint),
    filled: true,
    fillColor: Palette.surface,
    contentPadding: const EdgeInsets.all(Spacing.controlGap),
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Palette.line),
    ),
    enabledBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Palette.line),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Palette.lineStrong),
    ),
  );

  void _analyze(String input, EntryAnalyzer analyzer) {
    setState(() {
      _entries = analyzer.analyze(input);
      _initialCategories = [for (final entry in _entries) entry.category];
      _invalidAmounts.clear();
      _errorMessage = null;
    });
  }

  void _updateEntry(int index, AnalyzedEntry entry) {
    setState(() {
      _entries = List.of(_entries)..[index] = entry;
      _errorMessage = null;
    });
  }

  void _setAmountValidity(int index, bool valid) {
    setState(() {
      if (valid) {
        _invalidAmounts.remove(index);
      } else {
        _invalidAmounts.add(index);
      }
    });
  }

  Future<void> _save() async {
    if (ref.read(isBusyProvider)) return;
    if (_entries.isEmpty || _invalidAmounts.isNotEmpty) {
      setState(() {
        _errorMessage = _entries.isEmpty
            ? 'NOMINALNYA MANA?'
            : 'NOMINAL TIDAK VALID';
      });
      return;
    }

    final entries = List<AnalyzedEntry>.of(_entries);
    final initialCategories = List<Category>.of(_initialCategories);
    final createdAt = DateTime.now();
    final repository = ref.read(transactionRepositoryProvider);
    final operation = ref.read(operationControllerProvider).run(() async {
      for (var index = 0; index < entries.length; index++) {
        final entry = entries[index];
        await repository.add(
          Transaction(
            id: 'typed-${createdAt.microsecondsSinceEpoch}-$index',
            amountRp: entry.amountRp,
            note: entry.text,
            category: entry.category,
            createdAt: createdAt,
            source: TransactionSource.typed,
          ),
        );
      }
      final learner = await ref.read(categoryLearnerProvider.future);
      for (var index = 0; index < entries.length; index++) {
        final entry = entries[index];
        if (entry.text.trim().isEmpty) continue;
        await learner.learn(
          entry.text,
          entry.category,
          weight: entry.category == initialCategories[index] ? 1 : 3,
        );
      }
    });
    setState(() => _errorMessage = null);
    _close();
    try {
      await operation;
    } on Object catch (error, stackTrace) {
      if (mounted) {
        setState(() {
          _errorMessage = 'CATATAN GAGAL DISIMPAN: $error';
        });
      } else {
        Error.throwWithStackTrace(error, stackTrace);
      }
    }
  }

  void _close() => Navigator.of(context).pop();
}

class EntryPreviewRow extends StatefulWidget {
  const EntryPreviewRow({
    super.key,
    required this.index,
    required this.entry,
    required this.onChanged,
    required this.onAmountValidityChanged,
    required this.onCategoryChanged,
  });

  final int index;
  final AnalyzedEntry entry;
  final ValueChanged<AnalyzedEntry> onChanged;
  final ValueChanged<bool> onAmountValidityChanged;
  final ValueChanged<Category> onCategoryChanged;

  @override
  State<EntryPreviewRow> createState() => _EntryPreviewRowState();
}

class _EntryPreviewRowState extends State<EntryPreviewRow> {
  late final TextEditingController _amountController;
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.entry.amountRp.toString(),
    );
    _textController = TextEditingController(text: widget.entry.text);
  }

  @override
  void didUpdateWidget(covariant EntryPreviewRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.amountRp != widget.entry.amountRp &&
        _amountController.text != widget.entry.amountRp.toString()) {
      _amountController.text = widget.entry.amountRp.toString();
    }
    if (oldWidget.entry.text != widget.entry.text &&
        _textController.text != widget.entry.text) {
      _textController.text = widget.entry.text;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: Spacing.controlGap),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Palette.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: Spacing.entryAmountFieldWidth,
              child: TextField(
                key: ValueKey('entry-amount-${widget.index}'),
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTypography.amount(),
                decoration: _fieldDecoration('NOMINAL'),
                onChanged: _amountChanged,
              ),
            ),
            const SizedBox(width: Spacing.controlGap),
            Expanded(
              child: TextField(
                key: ValueKey('entry-note-${widget.index}'),
                controller: _textController,
                style: AppTypography.body(),
                decoration: _fieldDecoration('CATATAN'),
                onChanged: (text) =>
                    widget.onChanged(widget.entry.copyWith(text: text)),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.controlGap),
        Row(
          children: [
            Text('KATEGORI', style: AppTypography.label()),
            const SizedBox(width: Spacing.controlGap),
            PopupMenuButton<Category>(
              onSelected: widget.onCategoryChanged,
              color: Palette.surface,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
              itemBuilder: (context) => [
                for (final category in Category.values)
                  PopupMenuItem<Category>(
                    value: category,
                    child: Text(category.label, style: AppTypography.mono()),
                  ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTag(text: widget.entry.category.label),
                  const SizedBox(width: Spacing.hairline),
                  const Icon(
                    LucideIcons.chevronDown,
                    size: Spacing.iconSmall,
                    color: Palette.muted,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (widget.entry.confidence < 0.6) ...[
          const SizedBox(height: Spacing.controlGap),
          Text('PILIH KATEGORI', style: AppTypography.label()),
          const SizedBox(height: Spacing.controlGap),
          Wrap(
            spacing: Spacing.controlGap,
            runSpacing: Spacing.controlGap,
            children: [
              for (final category in Category.values)
                AppButton(
                  label: category.label,
                  variant: AppButtonVariant.outline,
                  onPressed: () => widget.onCategoryChanged(category),
                ),
            ],
          ),
        ],
      ],
    ),
  );

  InputDecoration _fieldDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: AppTypography.label(),
    filled: true,
    fillColor: Palette.surface,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: Spacing.controlGap,
      vertical: Spacing.hairline,
    ),
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Palette.line),
    ),
    enabledBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Palette.line),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Palette.lineStrong),
    ),
  );

  void _amountChanged(String value) {
    final amount = int.tryParse(value);
    if (amount == null || amount <= 0) {
      widget.onAmountValidityChanged(false);
      return;
    }
    widget.onAmountValidityChanged(true);
    widget.onChanged(widget.entry.copyWith(amountRp: amount));
  }
}
