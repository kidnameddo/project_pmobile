import 'dart:io';

import 'package:kasku/features/transactions/data/demo_transactions.dart';
import 'package:kasku/features/transactions/domain/transaction.dart';

Future<List<Transaction>> loadDemoTransactions({DateTime? now}) => Future.value(
  DemoTransactions.parse(
    File(DemoTransactions.assetPath).readAsStringSync(),
    now: now ?? DateTime.now(),
  ),
);
