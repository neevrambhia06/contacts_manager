import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

part 'sync_meta_dao.g.dart';

enum SyncMetaKey {
  /// The `skip` to use when fetching the next page.
  nextSkip,

  /// How many contacts the server has in all.
  total,
}

@DriftAccessor(tables: [SyncMeta])
class SyncMetaDao extends DatabaseAccessor<AppDatabase>
    with _$SyncMetaDaoMixin {
  SyncMetaDao(super.attachedDatabase);

  /// Returns null if nothing was saved yet.
  Future<int?> get(SyncMetaKey key) async {
    final row = await (select(
      syncMeta,
    )..where((m) => m.key.equals(key.name))).getSingleOrNull();
    return row == null ? null : int.parse(row.value);
  }

  Future<void> set(SyncMetaKey key, int value) => into(syncMeta)
      .insertOnConflictUpdate(
        SyncMetaCompanion.insert(key: key.name, value: '$value'),
      );
}
