import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/contact_search_notifier.dart';

class ContactSearchField extends ConsumerStatefulWidget {
  const ContactSearchField({super.key});

  @override
  ConsumerState<ContactSearchField> createState() => _ContactSearchFieldState();
}

class _ContactSearchFieldState extends ConsumerState<ContactSearchField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    ref.read(contactSearchProvider.notifier).onQueryChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _text,
      onChanged: ref.read(contactSearchProvider.notifier).onQueryChanged,
      textInputAction: TextInputAction.search,
      textAlignVertical: TextAlignVertical.center,
      autocorrect: false,
      decoration: InputDecoration(
        hintText: 'Search name or email',
        border: InputBorder.none,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: ValueListenableBuilder(
          valueListenable: _text,
          builder: (_, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.clear),
                  onPressed: _clear,
                ),
        ),
      ),
    );
  }
}
