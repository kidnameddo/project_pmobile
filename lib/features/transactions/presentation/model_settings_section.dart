import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/confirm_dialog.dart';

class ModelSettingsSection extends ConsumerStatefulWidget {
  const ModelSettingsSection({super.key});

  @override
  ConsumerState<ModelSettingsSection> createState() =>
      _ModelSettingsSectionState();
}

class _ModelSettingsSectionState extends ConsumerState<ModelSettingsSection> {
  String? _status;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final learnerState = ref.watch(categoryLearnerProvider);
    final isBusy = ref.watch(isBusyProvider);
    final learnerReady = learnerState.hasValue;
    final learnerError = learnerState.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('MODEL', style: AppTypography.label()),
        const SizedBox(height: Spacing.controlGap),
        Text(
          'Kembalikan kategori terpelajar ke data awal.',
          style: AppTypography.body(color: Palette.muted),
        ),
        const SizedBox(height: Spacing.controlGap),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: 'RESET MODEL',
            variant: AppButtonVariant.outline,
            onPressed: isBusy || !learnerReady ? null : _confirmReset,
          ),
        ),
        if (learnerError != null || _errorMessage != null) ...[
          const SizedBox(height: Spacing.controlGap),
          Text(
            _errorMessage ?? 'MODEL GAGAL DIMUAT: $learnerError',
            style: AppTypography.body(color: Palette.red),
          ),
        ],
        if (_status != null) ...[
          const SizedBox(height: Spacing.controlGap),
          Text(_status!, style: AppTypography.label(color: Palette.green)),
        ],
      ],
    );
  }

  Future<void> _confirmReset() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'RESET MODEL?',
      message: 'Hitungan belajar akan diganti dengan data awal.',
      confirmLabel: 'RESET',
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _status = null;
      _errorMessage = null;
    });
    try {
      await ref.read(operationControllerProvider).run(() async {
        await (await ref.read(categoryLearnerProvider.future)).reset();
      });
      if (!mounted) return;
      setState(() {
        _status = 'MODEL DIKEMBALIKAN KE AWAL';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'MODEL GAGAL DI-RESET: $error';
      });
    }
  }
}
