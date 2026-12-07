import 'dart:async';

import 'package:kasku/features/transactions/domain/app_settings.dart';
import 'package:kasku/features/transactions/domain/settings_repository.dart';

class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({this._settings = AppSettings.defaults});

  AppSettings _settings;
  final StreamController<AppSettings> _changes =
      StreamController<AppSettings>.broadcast(sync: true);

  @override
  Stream<AppSettings> watch() => Stream.multi((controller) {
    controller.add(_settings);
    final subscription = _changes.stream.listen(
      controller.add,
      onError: controller.addError,
    );
    controller.onCancel = subscription.cancel;
  });

  @override
  Future<void> update(AppSettings settings) async {
    _settings = settings;
    _changes.add(_settings);
  }
}
