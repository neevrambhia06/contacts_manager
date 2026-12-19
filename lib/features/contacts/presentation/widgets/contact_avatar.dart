import 'package:flutter/material.dart';

import '../../domain/entities/contact.dart';

/// The contact's photo, or their initials if there is none or it cannot load.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({super.key, required this.contact, this.radius = 20});

  final Contact contact;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initials = Text(
      _initials(contact),
      // The circle does not grow with the text size, so neither may the text.
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: radius * 0.8),
    );
    final imageUrl = contact.imageUrl;

    // Hidden from screen readers, as the name is always next to it.
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        child: imageUrl == null
            ? initials
            : ClipOval(
                child: Image.network(
                  imageUrl,
                  width: radius * 2,
                  height: radius * 2,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(child: initials),
                ),
              ),
      ),
    );
  }

  static String _initials(Contact contact) {
    final initials = [
      for (final name in [contact.firstName, contact.lastName ?? ''])
        // `characters` keeps an emoji or accented letter in one piece.
        if (name.trim().isNotEmpty) name.trim().characters.first,
    ];
    return initials.isEmpty ? '?' : initials.join().toUpperCase();
  }
}
