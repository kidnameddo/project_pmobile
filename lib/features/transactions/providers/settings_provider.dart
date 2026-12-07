import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasku/features/transactions/data/drift_settings_repository.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart';
import 'package:kasku/features/transactions/domain/settings_repository.dart';
import 'package:kasku/features/transactions/providers/transaction_providers.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(appDatabaseProvider).settingsDao),
);

final appSettingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);
