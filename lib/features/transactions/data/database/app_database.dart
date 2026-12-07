import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:kasku/features/transactions/domain/app_settings.dart' as domain;

part 'app_database.g.dart';

@DataClassName('TransactionRow')
class Transactions extends Table {
  TextColumn get id => text()();
  IntColumn get amountRp => integer()();
  TextColumn get note => text()();
  TextColumn get category => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get source => text().withDefault(const Constant('typed'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppSettingsRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get monthlyAllowanceRp => integer()();
  IntColumn get cycleStartDay => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class TokenCounts extends Table {
  TextColumn get token => text()();
  TextColumn get category => text()();
  IntColumn get count => integer()();

  @override
  Set<Column> get primaryKey => {token, category};
}

class CategoryCounts extends Table {
  TextColumn get category => text()();
  IntColumn get docs => integer()();

  @override
  Set<Column> get primaryKey => {category};
}

@DriftDatabase(
  tables: [Transactions, AppSettingsTable, TokenCounts, CategoryCounts],
  daos: [TransactionDao, SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'kasku',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(appSettingsTable).insert(
        AppSettingsTableCompanion.insert(
          monthlyAllowanceRp: domain.AppSettings.defaults.monthlyAllowanceRp,
          cycleStartDay: domain.AppSettings.defaults.cycleStartDay,
        ),
      );
    },
  );
}

@DriftAccessor(tables: [Transactions])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(super.db);

  Stream<List<TransactionRow>> watchAll() =>
      (select(transactions)..orderBy([
            (row) => OrderingTerm.desc(row.createdAt),
            (row) => OrderingTerm.asc(row.id),
          ]))
          .watch();

  Future<int> insert(TransactionsCompanion transaction) =>
      into(transactions).insert(transaction);

  Future<int> updateById(TransactionsCompanion transaction, String id) =>
      (update(
        transactions,
      )..where((row) => row.id.equals(id))).write(transaction);

  Future<int> deleteById(String id) =>
      (delete(transactions)..where((row) => row.id.equals(id))).go();

  Future<int> deleteAll() => delete(transactions).go();
}

@DriftAccessor(tables: [AppSettingsTable])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Stream<AppSettingsRow> watch() => (select(
    appSettingsTable,
  )..where((row) => row.id.equals(1))).watchSingle();

  Future<int> updateSettings(AppSettingsTableCompanion settings) => (update(
    appSettingsTable,
  )..where((row) => row.id.equals(1))).write(settings);
}
