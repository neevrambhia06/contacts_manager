import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/theme_mode.dart';
import 'features/contacts/data/sync/sync_engine.dart';

Future<void> main() async {
  // The sync engine uses plugins, which need this before runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Created here and not by ProviderScope, so syncing starts with the app and
  // not when some screen first needs it.
  final container = ProviderContainer();
  container.read(syncEngineProvider).start();
  // Loaded before the first frame, so it does not flash in the other theme.
  await container.read(themeModeProvider.future);

  runApp(
    UncontrolledProviderScope(container: container, child: const ContactsApp()),
  );
}
