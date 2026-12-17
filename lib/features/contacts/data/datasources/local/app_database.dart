import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../domain/entities/sync_status.dart';
import 'contacts_dao.dart';
import 'sync_meta_dao.dart';
import 'sync_queue_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Contacts, SyncQueue, SyncMeta],
  daos: [ContactsDao, SyncQueueDao, SyncMetaDao],
)
class AppDatabase extends _$AppDatabase {
  /// Takes the executor so tests can pass an in-memory database.
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Version 1 is the first release. When schemaVersion goes up, add the
      // steps here, e.g. `if (from < 2) await m.addColumn(...)`.
    },
  );
}

/// Lazy because finding the app's folder is async, and a provider is not.
QueryExecutor _openDatabaseFile() => LazyDatabase(() async {
  final folder = await getApplicationSupportDirectory();
  return NativeDatabase.createInBackground(
    File('${folder.path}/contacts.sqlite'),
  );
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(_openDatabaseFile());
  ref.onDispose(database.close);
  return database;
});

final contactsDaoProvider = Provider<ContactsDao>(
  (ref) => ref.watch(appDatabaseProvider).contactsDao,
);

final syncQueueDaoProvider = Provider<SyncQueueDao>(
  (ref) => ref.watch(appDatabaseProvider).syncQueueDao,
);

final syncMetaDaoProvider = Provider<SyncMetaDao>(
  (ref) => ref.watch(appDatabaseProvider).syncMetaDao,
);
