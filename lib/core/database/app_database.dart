import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

/// Persisted scanned or created QR/barcode entries.
class HistoryItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rawValue => text()();
  TextColumn get formatName => text()();
  TextColumn get contentType => text()();
  TextColumn get title => text()();
  TextColumn get subtitle => text().nullable()();

  /// Either 'scanned' or 'created'.
  TextColumn get source => text()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Single-row table for user preferences.
class AppSettingsTable extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get vibrateOnScan => boolean().withDefault(const Constant(true))();
  BoolColumn get beepOnScan => boolean().withDefault(const Constant(false))();
  BoolColumn get autoCopy => boolean().withDefault(const Constant(false))();
  BoolColumn get autoOpenLinks =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get saveHistory => boolean().withDefault(const Constant(true))();

  /// 'system', 'light', or 'dark'.
  TextColumn get themeMode => text().withDefault(const Constant('system'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [HistoryItems, AppSettingsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'qr_scanner_db'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.addColumn(
              appSettingsTable,
              appSettingsTable.autoOpenLinks,
            );
          }
        },
      );
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
