import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../contacts_di.dart';
import '../../domain/entities/contact.dart';

/// One contact by its local id. Null if it does not exist or was deleted.
final contactProvider = StreamProvider.autoDispose.family<Contact?, String>(
  (ref, localId) => ref.watch(watchContactProvider)(localId),
);
