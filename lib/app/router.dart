import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/contacts/presentation/screens/contact_detail_screen.dart';
import '../features/contacts/presentation/screens/contact_form_screen.dart';
import '../features/contacts/presentation/screens/contact_list_screen.dart';

/// Route names, so widgets navigate with `goNamed` instead of building paths.
abstract final class Routes {
  static const list = 'list';
  static const newContact = 'newContact';
  static const detail = 'detail';
  static const edit = 'edit';
}

/// A provider rather than a global, so every test gets its own router.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        name: Routes.list,
        builder: (context, state) => const ContactListScreen(),
        // Nested, so Back from any screen leads to its parent even when the
        // app was opened directly on a deep link.
        routes: [
          // Must come before ':id': routes match in order, and ':id' would
          // otherwise treat "new" as a contact id.
          GoRoute(
            path: 'contacts/new',
            name: Routes.newContact,
            builder: (context, state) => const ContactFormScreen(),
          ),
          GoRoute(
            path: 'contacts/:id',
            name: Routes.detail,
            builder: (context, state) =>
                ContactDetailScreen(localId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                name: Routes.edit,
                builder: (context, state) =>
                    ContactFormScreen(localId: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
