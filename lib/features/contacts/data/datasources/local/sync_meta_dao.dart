import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

part 'sync_meta_dao.g.dart';

/// A key together with the type of its value, so a date cannot be saved or
/// read under a key meant for a number. Values are stored with `toString()`.
class SyncMetaKey<T extends Object> {
  const SyncMetaKey._(this.name, this.parse);

  final String name;
  final T Function(String) parse;

  /// The `skip` to use when fetching the next page.
  static const nextSkip = SyncMetaKey<int>._('nextSkip', int.parse);

  /// How many contacts the server has in all.
  static const total = SyncMetaKey<int>._('total', int.parse);
  static const lastRefreshedAt = SyncMetaKey<DateTime>._(
    'lastRefreshedAt',
    DateTime.parse,
  );
}

@DriftAccessor(tables: [SyncMeta])
class SyncMetaDao extends DatabaseAccessor<AppDatabase>
    with _$SyncMetaDaoMixin {
  SyncMetaDao(super.attachedDatabase);

  /// Returns null if nothing was saved yet.
  Future<T?> get<T extends Object>(SyncMetaKey<T> key) async {
    final row = await (select(
      syncMeta,
    )..where((m) => m.key.equals(key.name))).getSingleOrNull();
    return row == null ? null : key.parse(row.value);
  }

  Future<void> set<T extends Object>(SyncMetaKey<T> key, T value) =>
      into(syncMeta).insertOnConflictUpdate(
        SyncMetaCompanion.insert(key: key.name, value: value.toString()),
      );
}
