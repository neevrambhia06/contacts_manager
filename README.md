# Contacts Manager

An offline-first contacts app built with Flutter, using
[dummyjson.com/users](https://dummyjson.com/docs/users) as its API.

## Setup

Built with **Flutter 3.47.7** (stable), Dart 3.13.5.

```sh
flutter pub get
flutter run
```

Generated files are committed, so this is only needed after changing a model:

```sh
dart run build_runner build --delete-conflicting-outputs
```

## Offline sync

Screens only ever read the local database. A change is saved to the contact and
to the `sync_queue` table in one transaction, then sent by the `SyncEngine`.

**One queue item per contact.** A new change is merged into the one that is
already waiting, so the server never gets changes for one contact out of order:

| Waiting | New | Result |
|---|---|---|
| create | update | create, with the new data |
| create | delete | both disappear: the server never knew the contact |
| update | update | update, with the new data |
| update | delete | delete |
| delete | any | rejected, the contact is gone |

**Conflict: a contact changes while it is being sent.** Every merge raises the
item's `revision`. When the server answers, the engine removes the item only if
the revision is still the one it sent. Otherwise the newer data stays queued and
is sent next. If the contact was deleted meanwhile, a late answer does nothing.

**Failures.**

| Result | What happens |
|---|---|
| No connection, timeout | Retried for as long as it takes, waiting 2s, 4s, 8s... up to 5 minutes (±20%). Never marks the change as failed. Tried at once when the device comes back online. |
| 5xx, 408, 429, unexpected answer | Same waiting times, and at least `Retry-After` for a 429. Marked failed after 5 attempts. |
| Other 4xx | Marked failed at once, as the server would refuse it again. |
| 404 on update or delete | Counts as done: the contact is already gone there. |

A failed change is sent again when the user taps Retry or edits the contact.

The queue is sent at app start, after every change, when the device comes back
online, and by a timer set to the next retry.

## Dependencies

- `sqlite3_flutter_libs` is not needed: drift 2.32+ bundles SQLite itself.

## Tests

```sh
flutter test
```

## Assumptions

- The app targets Android and iOS only.
- Only names, email, phone, city and company can be edited. Photo, birth date
  and gender are shown as the API returns them.
- Contacts created on this device stay `isLocalOnly` after sync and get no
  remote id, because dummyjson never persists them and returns the same id for
  every create. Later updates and deletes complete locally without a network
  call, as the server has nothing to update or delete.
- dummyjson doesn't persist writes, so once a contact is edited locally, the
  local version is authoritative and server refreshes no longer overwrite it.
- Server contacts are listed by id, the order the API uses.
- At start the list shows what is saved, and loads a page only if fewer than 20
  contacts are. Pull to refresh to get the latest data.
- Search always shows matches from the local database; the server only adds to
  it. "Offline results" appears whenever the server could not be asked, also
  when it answers with an error.

## Known issues

- Online search saves only the first 20 matches. Older local matches still show.
- If the app is killed after the server handled a create but before the result
  was saved, the create is sent again. And if a contact is deleted while its
  create is being sent, the server is not told to delete it. Both are harmless
  with dummyjson, but a real server would need the local id sent along to spot
  duplicates, and a follow-up delete.
- Offline search ignores case for English letters only (SQLite's `LIKE`), so
  "é" does not find "É".
- `go_router` is pinned to 17.x. Version 18 looks for `MaterialApp` from the
  separate `material_ui` package, so with `package:flutter/material.dart` it
  would silently drop Material page transitions.
