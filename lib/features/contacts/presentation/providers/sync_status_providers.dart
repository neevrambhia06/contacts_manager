import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../contacts_di.dart';

final failedCountProvider = StreamProvider(
  (ref) => ref.watch(watchFailedCountProvider)(),
);

final pendingChangesProvider = StreamProvider(
  (ref) => ref.watch(watchPendingChangesProvider)(),
);
