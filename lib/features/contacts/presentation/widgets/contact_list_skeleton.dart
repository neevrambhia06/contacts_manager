import 'package:flutter/material.dart';

/// Grey shapes in place of the contacts while the first page loads.
class ContactListSkeleton extends StatelessWidget {
  const ContactListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    Widget bar(double width) => Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width,
        height: 12,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );

    return Semantics(
      label: 'Loading contacts',
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 12,
        itemBuilder: (_, _) => ListTile(
          leading: CircleAvatar(backgroundColor: color),
          title: bar(140),
          subtitle: Column(children: [bar(200), bar(120)]),
        ),
      ),
    );
  }
}
