import 'package:flutter/material.dart';

/// Creates a contact when [localId] is null, otherwise edits that contact.
class ContactFormScreen extends StatelessWidget {
  const ContactFormScreen({super.key, this.localId});

  final String? localId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(localId == null ? 'New contact' : 'Edit contact'),
      ),
    );
  }
}
