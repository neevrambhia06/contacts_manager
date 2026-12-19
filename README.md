# Contacts Manager

An offline-first contacts app for Android and iOS, using
[dummyjson.com/users](https://dummyjson.com/docs/users) as its API. You can
list, search, create, edit and delete contacts with or without a connection.
Changes are saved on the device at once and sent to the server when possible.

Built with **Flutter 3.47.7** (stable) and **Dart 3.13.5**.

**Demo:** APK: _link to be added_ · Screen recording: _link to be added_

## Setup

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Generated files are committed, so the second step is only needed after changing
a drift table or a freezed/json model.

## Architecture

Three layers inside one feature folder. **Domain** holds the entities, the
`ContactsRepository` interface and the use cases, and depends on neither of the
others. **Presentation** and **data** both depend on domain, never on each
other.

```mermaid
flowchart LR
  subgraph presentation
    UI[Screens and widgets] --> N[Riverpod notifiers]
  end
  subgraph domain
    UC[Use cases] --> RI[ContactsRepository<br/>interface]
  end
  subgraph data
    R[ContactsRepositoryImpl]
    R --> DB[(Local: drift<br/>contacts, sync_queue, sync_meta)]
    R --> API[Remote: dio]
    R -- "flush() after a change" --> S[SyncEngine]
    S --> DB
    S --> API
  end
  DI{{contacts_di.dart}}
  N --> DI
  DI -- provides --> UC
  DI -- injects --> R
  R -. implements .-> RI
  API --> SRV[(dummyjson.com)]
```

- **The database is the only thing screens read.** Network calls save to it, and
  drift's streams update the UI. Offline and online use the same code path.
- **`contacts_di.dart`** sits next to the three layers, not in one of them. It is
  the only file that connects domain to data: it builds each use case with the
  real repository. Presentation imports this file and never a data class, and
  widget tests replace everything behind it with one override.
- **`SyncEngine`** is started in `main.dart`, so changes left over from the last
  run are sent before any screen asks for them.
- Errors change type at the layer border: dio errors become a
  `RemoteException` in the data source, then a sealed `Failure` in the
  repository. The UI only knows `Failure`.

| Choice | Why |
|---|---|
| Riverpod | State and dependency injection in one tool, checked at compile time. Providers can be overridden in tests without a widget tree or a service locator. |
| drift | Type-safe SQL with queries that can be watched, and real transactions, which the sync queue needs: a contact and its queued change are saved together or not at all. It bundles SQLite, so `sqlite3_flutter_libs` is not needed. |
| go_router, pinned to 17.x | Version 18 looks for `MaterialApp` from the separate `material_ui` package. With `package:flutter/material.dart` it would silently drop Material page transitions. |

## Sync queue

**Lifecycle**

1. A change is saved to the contact (`pending`) and to `sync_queue` in **one
   transaction**. The UI is done at this point.
2. `SyncEngine` sends due items one at a time, oldest first. Items that could
   not reach the server go behind the others, so one that always times out
   cannot block the rest.
3. On success the item is removed and the contact becomes `synced`. An item
   leaves the queue only after the server answered, so a dropped connection
   loses nothing.

**One item per contact.** `contactLocalId` is unique in the queue. A new change
is merged into the one that is waiting (see the table below), so changes to one
contact can never arrive out of order.

**In-flight safety.** Every merge raises the item's `revision`. When an answer
arrives, the engine compares the revision it sent with the current one:

- Same: the item is done.
- Different: the user changed the contact meanwhile, so the newer data stays
  queued and is sent next. A create that went through becomes an update.
- Item gone: the contact was deleted meanwhile, and the late answer is ignored.

**Triggers:** app start, after every change, when the device comes back online,
Retry, and one timer set to the next retry time. Only one flush runs at a time.
A request for another one during it makes it run once more.

**Failures**

| Answer | Retry | Marked failed |
|---|---|---|
| No connection, timeout | After 2s, 4s, 8s... up to 5 min, ±20% jitter. The flush stops, as other items would fail too. Tried at once when back online. | Never |
| 5xx, unreadable answer | Same waiting times, but the flush goes on with the next item. | After 5 attempts |
| 408, 429 | Like 5xx, but waits at least as long as `Retry-After` asks. | After 5 attempts |
| 404 on update or delete of a server contact | Counts as done: the contact is already gone there. | Never |
| Any other 4xx | None, as the server would refuse the same data again. | At once |

Network failures are counted separately from server failures, so a week offline
does not use up the 5 attempts.

**Waiting or failed.** _Waiting_ needs nothing from the user: the list shows a
cloud badge, plus a banner if the connection is down. _Failed_ stops automatic
retries and shows a red badge and a banner with **Retry**, which gives every
failed change 5 new attempts. Editing the contact also starts it again.

## Conflicts and ordering

| Waiting | New change | Result |
|---|---|---|
| nothing | any | queued as it is |
| create | update | create, with the new data |
| create | delete | both disappear: the server never knew the contact |
| update | update | update, with the new data |
| update | delete | delete |
| delete | any | rejected, the contact is gone |

**Edit, then delete offline.** The edit queues an `update`. The delete hides the
contact at once and turns that item into a `delete`. Once online, the server
gets one `DELETE` and never sees the edit.

**Create offline, then edit before sync.** The queue still holds one `create`,
now with the edited data. The server gets one `POST`.

**Create offline, then delete before sync.** The item and the contact are both
removed. Nothing is sent.

**Local edits win.** Once a contact was created or edited here it is marked
`isLocallyModified`, for good. Refresh, paging and search never overwrite such a
contact. This is right for dummyjson, which forgets every write: its copy is
always older than ours.

**Tombstones.** A deleted server contact stays in the database as a hidden row,
even after the delete has synced. Without it, the next refresh would bring the
contact back, as dummyjson still returns it.

**dummyjson quirks**

- Every create returns id **209** and nothing is stored. So the id is ignored,
  `remoteId` stays null, and contacts are identified by a UUID made on the
  device (server contacts by `remote-<id>`).
- A contact created here stays `isLocalOnly` after its create has synced. Later
  updates and deletes of it skip the network, as `/users/209` is a 404.

## Edge cases

| Case | What happens |
|---|---|
| Offline on first launch | "You're offline" with Retry. Loads by itself once online. |
| Connection drops while paging | Loaded contacts stay, with a message or Retry at the end. The page position is saved together with the page, so no page is skipped. |
| Connection drops while syncing | The item stays queued and is sent again after the backoff, or at once when back online. |
| Fast typing in search | 350 ms debounce, the previous request is cancelled, and a request number discards answers that still arrive late. |
| Create, then edit or delete before sync | Merged in the queue, see above. Also safe while the create is being sent. |
| Double tap on Save | The first tap sets `isSubmitting` before anything async runs, so the second one does nothing. |
| Long names, unusual characters | Lists cut off, details wrap. Names may have 50 characters, with an emoji counted as one. `%` and `_` in a search are plain text. |
| Rotation, small screens, large text | Text typed in a form survives rotation. Every screen scrolls and is tested at 320x568 and 568x320 with text at 200%. |

## Testing

```sh
flutter test
```

**240 tests**: 185 unit and 55 widget tests. No network, emulator or setup
needed. GitHub Actions runs them on every push, with `flutter analyze`.

- **Unit:** queue merging, sync engine (backoff, every failure type, changes
  made while a request is running, triggers), repository, DAOs against a real
  in-memory SQLite, JSON parsing, error mapping, validators, debouncing and the
  list and search notifiers.
- **Widget:** list, search, detail, form, routing, theme, dialogs, double tap on
  Save, and layouts on small screens with large text and an open keyboard.

**Coverage of data + domain: 95.2%** (453 of 476 lines), without `*.g.dart`,
`*.freezed.dart` and the drift table definitions:

```sh
flutter test --coverage && dart run tool/coverage.dart
```

The second command is a small script, so `lcov` is not needed. It lists each
file. What is left is mostly provider setup and opening the real database file.

## Status

**Completed:** paged list with pull to refresh, search (server and offline),
detail, create, edit and delete, offline queue with automatic and manual retry,
sync badges and banner, loading, empty and error states, light and dark theme
(follows the device until you pick one, then remembers it).

**Skipped:** sorting options, syncing while the app is closed, showing the user
two versions of a contact to choose from, and editing photo, birth date and
gender (shown as the API returns them).

**Known issues**

- iOS is untested, as this was built on Windows. Tested on an Android emulator
  (API 37).
- Online search saves only the first 20 matches. Older local matches still show.
- Offline search ignores case for English letters only (SQLite's `LIKE`), so
  "é" does not find "É".
- Photos are not stored on the device. Offline, initials are shown instead.
- A create can be sent twice if the app is killed, or the connection drops,
  after the server handled it but before the answer was saved. Harmless with
  dummyjson. A real server would need the local id sent along to spot
  duplicates.
- If a contact is deleted while its create is being sent, the server is not told
  to delete it. A real server would need a follow-up delete.

## Assumptions

- First name, email and phone are required. Last name, city and company are
  optional.
- dummyjson does not keep writes, so the local version of a changed contact is
  the right one.
- Server contacts are listed by id, the order the API uses. Contacts created
  here come first, newest on top.
- At start the list shows what is saved, and loads a page only if fewer than 20
  contacts are. Pull to refresh gets the latest first page.
- "Offline results" in search means that the server could not be asked, also
  when it answered with an error.
