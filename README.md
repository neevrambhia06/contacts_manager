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
- A change that fails 5 times is marked failed and waits for the user to retry
  or edit the contact. If the server rejects it (4xx), it is marked failed at
  once. A 404 on a server contact counts as done.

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
