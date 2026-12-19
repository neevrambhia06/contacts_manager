import 'dart:async';

import 'package:contacts_manager/core/error/failures.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact_draft.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_detail_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_form_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_contacts_repository.dart';
import '../test_app.dart';

void main() {
  late FakeContactsRepository repository;

  setUp(() => repository = FakeContactsRepository());

  Future<void> openNew(WidgetTester tester) =>
      openApp(tester, repository, path: '/contacts/new');

  Future<void> openEdit(WidgetTester tester) {
    repository.save([
      testContact(1, firstName: 'Ava').copyWith(
        lastName: 'Stone',
        email: 'ava@example.com',
        phone: '+81 965-431-3024',
        company: 'Dooley',
      ),
    ]);
    return openApp(tester, repository, path: '/contacts/remote-1/edit');
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> fillIn(WidgetTester tester) async {
    await tester.enterText(field('First name'), ' Ava ');
    await tester.enterText(field('Email'), 'ava@example.com ');
    await tester.enterText(field('Phone'), '(020) 7946 0958');
    await tester.pump();
  }

  const filledIn = ContactDraft(
    firstName: 'Ava',
    email: 'ava@example.com',
    phone: '(020) 7946 0958',
  );

  group('errors', () {
    testWidgets('show under each invalid field after Save', (tester) async {
      await openNew(tester);
      expect(find.text('Enter a first name'), findsNothing);

      await tester.enterText(field('Email'), 'ava@');
      await tester.enterText(field('Phone'), '555-CALL-NOW');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      for (final (label, error) in [
        ('First name', 'Enter a first name'),
        ('Email', 'Enter an email like name@example.com'),
        ('Phone', 'Use only digits, spaces, + - ( )'),
      ]) {
        expect(
          find.descendant(of: field(label), matching: find.text(error)),
          findsOneWidget,
          reason: label,
        );
      }
      expect(repository.created, isEmpty);
      expect(find.byType(ContactFormScreen), findsOneWidget);
    });

    testWidgets('show when leaving a field, only for that field', (
      tester,
    ) async {
      await openNew(tester);
      await tester.enterText(field('Email'), 'ava@');
      await tester.pump();
      expect(find.text('Enter an email like name@example.com'), findsNothing);

      await tester.showKeyboard(field('Phone'));
      await tester.pumpAndSettle();

      expect(find.text('Enter an email like name@example.com'), findsOneWidget);
      expect(find.text('Enter a phone number'), findsNothing);
      expect(find.text('Enter a first name'), findsNothing);
    });

    testWidgets('go away once fixed', (tester) async {
      await openNew(tester);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a first name'), findsOneWidget);

      await tester.enterText(field('First name'), 'Ava');
      await tester.pumpAndSettle();
      expect(find.text('Enter a first name'), findsNothing);
    });
  });

  testWidgets('valid input creates the contact once and returns to the list', (
    tester,
  ) async {
    await openNew(tester);
    await fillIn(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.created, [filledIn]);
    expect(find.byType(ContactFormScreen), findsNothing);
    expect(find.byType(ContactListScreen), findsOneWidget);
  });

  testWidgets('tapping Save twice quickly creates the contact once', (
    tester,
  ) async {
    final saved = Completer<void>();
    repository.onChange = () => saved.future;
    await openNew(tester);
    await fillIn(tester);

    // No frame in between, so the button is not disabled yet.
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(repository.created, [filledIn]);

    // From the next frame on the button is disabled, with a spinner.
    expect(find.text('Save'), findsNothing);
    final button = find.ancestor(
      of: find.byType(CircularProgressIndicator),
      matching: find.byType(TextButton),
    );
    expect(tester.widget<TextButton>(button).enabled, isFalse);
    await tester.tap(button);

    // The screen waits for the save to finish.
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ContactFormScreen), findsOneWidget);
    saved.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ContactFormScreen), findsNothing);
    expect(repository.created, [filledIn]);
  });

  testWidgets('after a failed save the form stays and can be saved again', (
    tester,
  ) async {
    repository.onChange = () async => throw const CacheFailure();
    await openNew(tester);
    await fillIn(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't access the contacts on this device"),
      findsOneWidget,
    );
    expect(find.text('(020) 7946 0958'), findsOneWidget);

    repository.onChange = () async {};
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(ContactFormScreen), findsNothing);
  });

  group('edit', () {
    testWidgets('starts with the contact and saves the changes', (
      tester,
    ) async {
      await openEdit(tester);
      for (final text in [
        'Ava',
        'Stone',
        'ava@example.com',
        '+81 965-431-3024',
        'Dooley',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }

      await tester.enterText(field('First name'), 'Eva');
      await tester.enterText(field('Last name (optional)'), '');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(repository.updated, [
        (
          'remote-1',
          const ContactDraft(
            firstName: 'Eva',
            email: 'ava@example.com',
            phone: '+81 965-431-3024',
            company: 'Dooley',
          ),
        ),
      ]);
      expect(find.byType(ContactFormScreen), findsNothing);
      expect(find.byType(ContactDetailScreen), findsOneWidget);
    });

    testWidgets('without changes Save only closes the form', (tester) async {
      // No email or phone: what did not change is not checked either.
      repository.savePage(1, 1);
      await openApp(tester, repository, path: '/contacts/remote-1/edit');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(repository.updated, isEmpty);
      expect(find.byType(ContactDetailScreen), findsOneWidget);
      expect(find.byType(ContactFormScreen), findsNothing);
    });

    testWidgets('a contact that does not exist', (tester) async {
      await openApp(tester, repository, path: '/contacts/nonsense/edit');

      expect(find.text('Contact not found'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(ContactListScreen), findsOneWidget);
    });
  });

  group('leaving', () {
    testWidgets('without changes does not ask', (tester) async {
      await openEdit(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(ContactDetailScreen), findsOneWidget);
    });

    testWidgets('with changes asks first', (tester) async {
      await openEdit(tester);
      await tester.enterText(field('First name'), 'Eva');
      await tester.pump();

      // The system Back button or gesture.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('Eva'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(ContactFormScreen), findsNothing);
      expect(find.byType(ContactDetailScreen), findsOneWidget);
      expect(repository.updated, isEmpty);
    });
  });

  testOnSmallScreens('the form with errors and its dialog fit', (tester) async {
    await openNew(tester);
    expect(tester.takeException(), isNull);

    await tester.enterText(field('First name'), 'a' * 51);
    await tester.enterText(field('Phone'), '555-CALL-NOW');
    // Room taken by the keyboard.
    tester.view.viewInsets = const FakeViewPadding(bottom: 150);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Use at most 50 characters'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testOnSmallScreens('Save brings the first invalid field into view', (
    tester,
  ) async {
    await openNew(tester);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    expect(field('First name').hitTestable(), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(field('First name').hitTestable(), findsOneWidget);
  });
}
