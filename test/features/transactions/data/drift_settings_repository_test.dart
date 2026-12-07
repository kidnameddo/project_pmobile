import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasku/features/transactions/data/database/app_database.dart';
import 'package:kasku/features/transactions/data/drift_settings_repository.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart';

void main() {
  test('creates default settings and emits updates', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftSettingsRepository(database.settingsDao);
    final stream = StreamIterator(repository.watch());
    addTearDown(stream.cancel);

    expect(await stream.moveNext(), isTrue);
    expect(stream.current.monthlyAllowanceRp, 1500000);
    expect(stream.current.cycleStartDay, 1);

    const updatedSettings = AppSettings(
      monthlyAllowanceRp: 1750000,
      cycleStartDay: 31,
    );
    await repository.update(updatedSettings);

    expect(await stream.moveNext(), isTrue);
    expect(
      stream.current.monthlyAllowanceRp,
      updatedSettings.monthlyAllowanceRp,
    );
    expect(stream.current.cycleStartDay, updatedSettings.cycleStartDay);
  });

  test('AppSettings rejects cycle days outside 1-31', () {
    expect(
      () => AppSettings(monthlyAllowanceRp: 1500000, cycleStartDay: 0),
      throwsAssertionError,
    );
    expect(
      () => AppSettings(monthlyAllowanceRp: 1500000, cycleStartDay: 32),
      throwsAssertionError,
    );
  });
}
