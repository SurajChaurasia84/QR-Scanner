import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';

/// Immutable user preferences model.
class AppSettings {
  const AppSettings({
    this.vibrateOnScan = true,
    this.beepOnScan = false,
    this.autoCopy = false,
    this.autoOpenLinks = false,
    this.saveHistory = true,
    this.themeMode = ThemeMode.system,
  });

  final bool vibrateOnScan;
  final bool beepOnScan;
  final bool autoCopy;
  final bool autoOpenLinks;
  final bool saveHistory;
  final ThemeMode themeMode;

  static ThemeMode parseThemeMode(String value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String serializeThemeMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }
}

/// Drift-backed repository for reading and updating app settings.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<void> _ensureRowExists() async {
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
          const AppSettingsTableCompanion(id: Value(1)),
        );
  }

  Stream<AppSettings> watchSettings() {
    final query = _db.select(_db.appSettingsTable)
      ..where((t) => t.id.equals(1));
    return query.watchSingleOrNull().map((row) {
      if (row == null) return const AppSettings();
      return AppSettings(
        vibrateOnScan: row.vibrateOnScan,
        beepOnScan: row.beepOnScan,
        autoCopy: row.autoCopy,
        autoOpenLinks: row.autoOpenLinks,
        saveHistory: row.saveHistory,
        themeMode: AppSettings.parseThemeMode(row.themeMode),
      );
    });
  }

  Future<AppSettings> getSettings() async {
    final row = await (_db.select(_db.appSettingsTable)
          ..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (row == null) return const AppSettings();
    return AppSettings(
      vibrateOnScan: row.vibrateOnScan,
      beepOnScan: row.beepOnScan,
      autoCopy: row.autoCopy,
      autoOpenLinks: row.autoOpenLinks,
      saveHistory: row.saveHistory,
      themeMode: AppSettings.parseThemeMode(row.themeMode),
    );
  }

  Future<void> setVibrateOnScan(bool value) async {
    await _ensureRowExists();
    await (_db.update(_db.appSettingsTable)..where((t) => t.id.equals(1)))
        .write(AppSettingsTableCompanion(vibrateOnScan: Value(value)));
  }

  Future<void> setBeepOnScan(bool value) async {
    await _ensureRowExists();
    await (_db.update(_db.appSettingsTable)..where((t) => t.id.equals(1)))
        .write(AppSettingsTableCompanion(beepOnScan: Value(value)));
  }

  Future<void> setAutoCopy(bool value) async {
    await _ensureRowExists();
    await (_db.update(_db.appSettingsTable)..where((t) => t.id.equals(1)))
        .write(AppSettingsTableCompanion(autoCopy: Value(value)));
  }

  Future<void> setAutoOpenLinks(bool value) async {
    await _ensureRowExists();
    await (_db.update(_db.appSettingsTable)..where((t) => t.id.equals(1)))
        .write(AppSettingsTableCompanion(autoOpenLinks: Value(value)));
  }

  Future<void> setSaveHistory(bool value) async {
    await _ensureRowExists();
    await (_db.update(_db.appSettingsTable)..where((t) => t.id.equals(1)))
        .write(AppSettingsTableCompanion(saveHistory: Value(value)));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _ensureRowExists();
    await (_db.update(_db.appSettingsTable)..where((t) => t.id.equals(1)))
        .write(
      AppSettingsTableCompanion(
        themeMode: Value(AppSettings.serializeThemeMode(mode)),
      ),
    );
  }

  Future<void> resetToDefaults() async {
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
          const AppSettingsTableCompanion(
            id: Value(1),
            vibrateOnScan: Value(true),
            beepOnScan: Value(false),
            autoCopy: Value(false),
            autoOpenLinks: Value(false),
            saveHistory: Value(true),
            themeMode: Value('system'),
          ),
        );
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(appDatabaseProvider));
});

final settingsStreamProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});
