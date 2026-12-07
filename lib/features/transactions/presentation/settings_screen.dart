import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/features/entry/presentation/entry_flow.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/features/transactions/data/demo_transactions.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/insights/presentation/forecast_summary_panel.dart';
import 'package:kasku/features/transactions/presentation/model_settings_section.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/features/insights/providers/forecast_provider.dart';
import 'package:kasku/features/transactions/presentation/settings_skeleton.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/error_state.dart';
import 'package:kasku/ui/widgets/section_heading.dart';
import 'package:kasku/ui/widgets/confirm_dialog.dart';
import 'package:kasku/ui/widgets/skeleton/busy_overlay.dart';

typedef DemoTransactionsLoader = Future<List<Transaction>> Function(
  DateTime now,
);

final demoTransactionsLoaderProvider = Provider<DemoTransactionsLoader>(
  (ref) =>
      (now) => DemoTransactions.load(now: now),
);

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  var _monthlyAllowanceRp = AppSettings.defaults.monthlyAllowanceRp;
  var _cycleStartDay = AppSettings.defaults.cycleStartDay;
  String? _savedMessage;
  String? _demoMessage;
  String? _deleteMessage;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final settingsState = ref.watch(appSettingsProvider);
    final transactionsState = ref.watch(transactionsProvider);
    final forecastState = ref.watch(forecastProvider);
    final isBusy = ref.watch(isBusyProvider);

    return settingsState.when(
      loading: () => const SettingsSkeleton(),
      error: (error, stackTrace) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(appSettingsProvider),
      ),
      data: (settings) => BusyOverlay(
        loading:
            settingsState.isLoading ||
            transactionsState.isLoading ||
            forecastState.isLoading,
        skeleton: const SettingsSkeleton(),
        child: _content(context, settings, isBusy, transactionsState),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppSettings settings,
    bool isBusy,
    AsyncValue<List<Transaction>> transactionsState,
  ) {
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    final errorMessage = _errorMessage;
    final savedMessage = _savedMessage;
    final transactions = transactionsState.asData?.value;
    final transactionCount = transactions?.length ?? 0;
    final canDeleteAll =
        !isBusy &&
        !transactionsState.isLoading &&
        transactionsState.hasValue &&
        transactionCount > 0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(phone ? Spacing.pagePhone : Spacing.pageTablet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: SectionHeading(title: 'PENGATURAN')),
              if (!phone)
                AppButton(
                  label: 'CATAT',
                  variant: AppButtonVariant.solid,
                  leadingIcon: LucideIcons.plus,
                  onPressed: () => showEntryPanel(context),
                ),
            ],
          ),
          const SizedBox(height: Spacing.sectionGap),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _fieldLabel('UANG SAKU BULANAN'),
                const SizedBox(height: Spacing.controlGap),
                TextFormField(
                  key: ValueKey('allowance-${settings.monthlyAllowanceRp}'),
                  initialValue: settings.monthlyAllowanceRp.toString(),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppTypography.amount(),
                  decoration: _decoration('NOMINAL RUPIAH'),
                  validator: _validateAllowance,
                  onSaved: (value) {
                    _monthlyAllowanceRp =
                        int.tryParse(value ?? '') ?? _monthlyAllowanceRp;
                  },
                ),
                const SizedBox(height: Spacing.sectionGap),
                _fieldLabel('TANGGAL UANG SAKU MASUK'),
                const SizedBox(height: Spacing.controlGap),
                TextFormField(
                  key: ValueKey('cycle-day-${settings.cycleStartDay}'),
                  initialValue: settings.cycleStartDay.toString(),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppTypography.mono(),
                  decoration: _decoration('1-31'),
                  validator: _validateCycleStartDay,
                  onSaved: (value) {
                    _cycleStartDay =
                        int.tryParse(value ?? '') ?? _cycleStartDay;
                  },
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: Spacing.sectionGap),
                  Text(
                    errorMessage,
                    style: AppTypography.body(color: Palette.red),
                  ),
                ],
                const SizedBox(height: Spacing.sectionGap),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppButton(
                      label: 'SIMPAN',
                      variant: AppButtonVariant.solid,
                      onPressed: isBusy ? null : _save,
                    ),
                    if (savedMessage != null) ...[
                      const SizedBox(height: Spacing.controlGap),
                      Text(
                        savedMessage,
                        style: AppTypography.mono(
                          size: Spacing.fontMonoButton,
                          color: Palette.green,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!wide) ...[
            const SizedBox(height: Spacing.sectionGap),
            const ForecastSummaryPanel(),
            const SizedBox(height: Spacing.sectionGap),
          ] else
            const SizedBox(height: Spacing.controlGap),
          const SizedBox(height: Spacing.sectionGap),
          Text('DATA', style: AppTypography.label()),
          const SizedBox(height: Spacing.controlGap),
          Text(
            'Menghapus semua catatan transaksi. Model kategori tidak ikut terhapus.',
            style: AppTypography.body(color: Palette.muted),
          ),
          const SizedBox(height: Spacing.controlGap),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: Spacing.controlGap,
                runSpacing: Spacing.controlGap,
                children: [
                  AppButton(
                    label: 'ISI DATA CONTOH',
                    variant: AppButtonVariant.outline,
                    onPressed: isBusy || transactions == null
                        ? null
                        : () => _insertDemoTransactions(transactions),
                  ),
                  AppButton(
                    label: 'HAPUS SEMUA RIWAYAT',
                    variant: AppButtonVariant.outline,
                    onPressed: canDeleteAll
                        ? () => _deleteAll(transactionCount)
                        : null,
                  ),
                ],
              ),
              if (_demoMessage != null) ...[
                const SizedBox(height: Spacing.controlGap),
                Text(
                  _demoMessage!,
                  style: AppTypography.label(color: Palette.green),
                ),
              ],
              if (_deleteMessage != null) ...[
                const SizedBox(height: Spacing.controlGap),
                Text(
                  _deleteMessage!,
                  style: AppTypography.label(color: Palette.green),
                ),
              ],
            ],
          ),
          const SizedBox(height: Spacing.controlGap),
          const ModelSettingsSection(),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) =>
      Text(text, style: AppTypography.label(color: Palette.muted));

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: AppTypography.label(color: Palette.faint),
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
    errorBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Palette.red),
    ),
    focusedErrorBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Palette.red),
    ),
  );

  String? _validateAllowance(String? value) {
    final allowance = int.tryParse(value ?? '');
    if (allowance == null || allowance <= 0) {
      return 'UANG SAKU HARUS LEBIH DARI NOL';
    }
    return null;
  }

  String? _validateCycleStartDay(String? value) {
    final day = int.tryParse(value ?? '');
    if (day == null || day < 1 || day > 31) {
      return 'TANGGAL HARUS ANTARA 1-31';
    }
    return null;
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    form.save();

    setState(() {
      _savedMessage = null;
      _demoMessage = null;
      _deleteMessage = null;
      _errorMessage = null;
    });
    try {
      await ref
          .read(operationControllerProvider)
          .run(
            () => ref
                .read(settingsRepositoryProvider)
                .update(
                  AppSettings(
                    monthlyAllowanceRp: _monthlyAllowanceRp,
                    cycleStartDay: _cycleStartDay,
                  ),
                ),
          );
      if (!mounted) return;
      setState(() {
        _savedMessage = 'PENGATURAN TERSIMPAN';
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'PENGATURAN GAGAL DISIMPAN: $error';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'PENGATURAN GAGAL DISIMPAN: $error';
      });
    }
  }

  Future<void> _insertDemoTransactions(List<Transaction> existing) async {
    setState(() {
      _savedMessage = null;
      _demoMessage = null;
      _deleteMessage = null;
      _errorMessage = null;
    });
    try {
      await ref.read(operationControllerProvider).run(() async {
        final repository = ref.read(transactionRepositoryProvider);
        final existingIds = existing
            .map((transaction) => transaction.id)
            .toSet();
        final demoTransactions = await ref.read(demoTransactionsLoaderProvider)(
          DateTime.now(),
        );
        for (final transaction in demoTransactions) {
          if (!existingIds.contains(transaction.id)) {
            await repository.add(transaction);
          }
        }
      });
      if (!mounted) return;
      setState(() {
        _demoMessage = 'DATA CONTOH DITAMBAHKAN';
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'DATA CONTOH GAGAL DITAMBAHKAN: $error';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'DATA CONTOH GAGAL DITAMBAHKAN: $error';
      });
    }
  }

  Future<void> _deleteAll(int count) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'HAPUS SEMUA RIWAYAT?',
      message: '$count catatan akan dihapus permanen.',
      confirmLabel: 'HAPUS',
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _savedMessage = null;
      _demoMessage = null;
      _deleteMessage = null;
      _errorMessage = null;
    });
    try {
      await ref
          .read(operationControllerProvider)
          .run(() => ref.read(transactionRepositoryProvider).deleteAll());
      if (!mounted) return;
      setState(() => _deleteMessage = 'SEMUA RIWAYAT DIHAPUS');
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'RIWAYAT GAGAL DIHAPUS: $error');
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'RIWAYAT GAGAL DIHAPUS: $error');
    }
  }
}
