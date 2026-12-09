import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../result/domain/barcode_content_parser.dart';

enum HistoryFilter { scanned, created, favorites }

/// Drift-backed repository for scanned and created barcode history.
class HistoryRepository {
  HistoryRepository(this._db);

  final AppDatabase _db;

  Stream<List<HistoryItem>> watchItems(
    HistoryFilter filter, {
    String query = '',
  }) {
    final stmt = _db.select(_db.historyItems);
    switch (filter) {
      case HistoryFilter.scanned:
        stmt.where((t) => t.source.equals('scanned'));
      case HistoryFilter.created:
        stmt.where((t) => t.source.equals('created'));
      case HistoryFilter.favorites:
        stmt.where((t) => t.isFavorite.equals(true));
    }

    final trimmed = query.trim().toLowerCase();
    if (trimmed.isNotEmpty) {
      stmt.where(
        (t) =>
            t.title.lower().contains(trimmed) |
            t.rawValue.lower().contains(trimmed) |
            t.contentType.lower().contains(trimmed) |
            t.formatName.lower().contains(trimmed),
      );
    }

    stmt.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return stmt.watch();
  }

  Future<int> saveEntry({
    required String rawValue,
    required String formatName,
    required String source,
    bool isFavorite = false,
  }) async {
    final parsed = BarcodeContentParser.parse(rawValue, formatName: formatName);
    return _db.into(_db.historyItems).insert(
          HistoryItemsCompanion.insert(
            rawValue: rawValue,
            formatName: formatName,
            contentType: parsed.type.label,
            title: parsed.displayTitle,
            subtitle: Value(parsed.displaySubtitle),
            source: source,
            isFavorite: Value(isFavorite),
          ),
        );
  }

  Future<void> setFavorite(int id, bool isFavorite) async {
    await (_db.update(_db.historyItems)..where((t) => t.id.equals(id))).write(
      HistoryItemsCompanion(isFavorite: Value(isFavorite)),
    );
  }

  Future<bool?> isFavoriteById(int id) async {
    final item = await (_db.select(_db.historyItems)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return item?.isFavorite;
  }

  Future<void> deleteItem(int id) async {
    await (_db.delete(_db.historyItems)..where((t) => t.id.equals(id))).go();
  }

  Future<int> restoreItem(HistoryItem item) {
    return _db.into(_db.historyItems).insert(
          HistoryItemsCompanion.insert(
            rawValue: item.rawValue,
            formatName: item.formatName,
            contentType: item.contentType,
            title: item.title,
            subtitle: Value(item.subtitle),
            source: item.source,
            isFavorite: Value(item.isFavorite),
            createdAt: Value(item.createdAt),
          ),
        );
  }

  Future<void> clearFilter(HistoryFilter filter) async {
    final stmt = _db.delete(_db.historyItems);
    switch (filter) {
      case HistoryFilter.scanned:
        stmt.where((t) => t.source.equals('scanned'));
      case HistoryFilter.created:
        stmt.where((t) => t.source.equals('created'));
      case HistoryFilter.favorites:
        await (_db.update(_db.historyItems)
              ..where((t) => t.isFavorite.equals(true)))
            .write(const HistoryItemsCompanion(isFavorite: Value(false)));
        return;
    }
    await stmt.go();
  }
}

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository(ref.watch(appDatabaseProvider));
});
