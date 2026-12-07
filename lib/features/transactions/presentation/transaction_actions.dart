import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';
import 'package:kasku/core/operation_controller.dart';

Future<void> deleteTransactionPermanently({
  required WidgetRef ref,
  required Transaction transaction,
  void Function()? dismissDetails,
}) async {
  final operation = ref.read(operationControllerProvider).run(() async {
    await ref.read(transactionRepositoryProvider).delete(transaction.id);
    ref.read(selectedTransactionIdProvider.notifier).select(null);
    dismissDetails?.call();
  });
  await operation;
}
