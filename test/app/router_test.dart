import 'package:contacts_manager/app/app.dart';
import 'package:contacts_manager/app/router.dart';
import 'package:contacts_manager/core/network/connectivity_service.dart';
import 'package:contacts_manager/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_detail_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_form_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_list_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/contacts/fake_contacts_repository.dart';

void main() {
  Future<void> openPath(WidgetTester tester, String path) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contactsRepositoryProvider.overrideWithValue(
            FakeContactsRepository(),
          ),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
        ],
        child: const ContactsApp(),
      ),
    );
    final element = tester.element(find.byType(ContactsApp));
    ProviderScope.containerOf(element).read(routerProvider).go(path);
    await tester.pumpAndSettle();
  }

  testWidgets('/ opens the list', (tester) async {
    await openPath(tester, '/');
    expect(find.byType(ContactListScreen), findsOneWidget);
  });

  testWidgets('/contacts/new opens an empty form, not a contact called "new"', (
    tester,
  ) async {
    await openPath(tester, '/contacts/new');
    final form = tester.widget<ContactFormScreen>(
      find.byType(ContactFormScreen),
    );
    expect(form.localId, isNull);
  });

  testWidgets('/contacts/:id opens that contact', (tester) async {
    await openPath(tester, '/contacts/abc');
    final detail = tester.widget<ContactDetailScreen>(
      find.byType(ContactDetailScreen),
    );
    expect(detail.localId, 'abc');
  });

  testWidgets('/contacts/:id/edit opens the form, and Back shows the contact', (
    tester,
  ) async {
    await openPath(tester, '/contacts/abc/edit');
    final form = tester.widget<ContactFormScreen>(
      find.byType(ContactFormScreen),
    );
    expect(form.localId, 'abc');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ContactDetailScreen), findsOneWidget);
  });
}
