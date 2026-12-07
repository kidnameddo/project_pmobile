import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kasku/core/operation_controller.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';
import 'package:kasku/features/transactions/providers/settings_provider.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';

final appReadyProvider = FutureProvider<void>((ref) async {
  final bootDuration = ref.watch(skeletonTimingProvider).boot;
  await Future.wait<void>([
    _ignoreFailure(ref.watch(transactionsProvider.future)),
    _ignoreFailure(ref.watch(appSettingsProvider.future)),
    _ignoreFailure(ref.watch(classifierServiceProvider.future)),
    _ignoreFailure(
      GoogleFonts.pendingFonts().timeout(const Duration(seconds: 2)),
    ),
    Future<void>.delayed(bootDuration),
  ]);
});

Future<void> _ignoreFailure<T>(Future<T> task) async {
  try {
    await task;
  } on Object {
    return;
  }
}
