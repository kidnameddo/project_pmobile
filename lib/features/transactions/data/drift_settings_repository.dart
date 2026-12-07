import 'package:drift/drift.dart';
import 'package:kasku/features/transactions/data/database/app_database.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart' as domain;
import 'package:kasku/features/transactions/domain/settings_repository.dart';

class DriftSettingsRepository implements SettingsRepository {
  const DriftSettingsRepository(this._dao);

  final SettingsDao _dao;

  @override
  Stream<domain.AppSettings> watch() => _dao.watch().map(
    (row) => domain.AppSettings(
      monthlyAllowanceRp: row.monthlyAllowanceRp,
      cycleStartDay: row.cycleStartDay,
    ),
  );

  @override
  Future<void> update(domain.AppSettings settings) async {
    final changed = await _dao.updateSettings(
      AppSettingsTableCompanion(
        monthlyAllowanceRp: Value(settings.monthlyAllowanceRp),
        cycleStartDay: Value(settings.cycleStartDay),
      ),
    );
    if (changed == 0) {
      throw StateError('Pengaturan uang saku tidak ditemukan.');
    }
  }
}
