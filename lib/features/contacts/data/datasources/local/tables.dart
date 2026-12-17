import 'package:drift/drift.dart';

import '../../../domain/entities/sync_status.dart';

/// Row class is named ContactRow so it does not clash with the entity.
@DataClassName('ContactRow')
class Contacts extends Table {
  TextColumn get localId => text()();

  /// Null until the server knows the contact. SQLite allows many nulls in a
  /// unique column.
  IntColumn get remoteId => integer().nullable().unique()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get company => text().nullable()();

  /// As the API sends it, e.g. "1996-5-30". Parsed when mapped to the entity.
  TextColumn get birthDate => text().nullable()();
  TextColumn get gender => text().nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  /// Deleted contacts stay as hidden rows. Otherwise the next refresh would
  /// bring them back, as the server still has them.
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isLocalOnly => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  /// Position in the list, lowest first.
  IntColumn get sortIndex => integer()();

  @override
  Set<Column<Object>> get primaryKey => {localId};
}

/// Local changes waiting to be sent, oldest first by [id].
@DataClassName('SyncQueueItem')
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get contactLocalId => text()();
  TextColumn get operation => textEnum<SyncOperation>()();

  /// JSON body to send.
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// When to retry after a failure. Null means as soon as possible.
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Small values about paging and refresh that must survive a restart.
@DataClassName('SyncMetaRow')
class SyncMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
