import 'package:kasku/features/transactions/domain/app_settings.dart';

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();

  Future<void> update(AppSettings settings);
}
