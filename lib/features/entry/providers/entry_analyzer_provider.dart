import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/features/entry/data/ml_entry_analyzer.dart';
import 'package:kasku/features/entry/domain/entry_analyzer.dart';
import 'package:kasku/features/entry/providers/classifier_providers.dart';

final entryAnalyzerProvider = FutureProvider<EntryAnalyzer>(
  (ref) async =>
      MlEntryAnalyzer(await ref.watch(classifierServiceProvider.future)),
);
