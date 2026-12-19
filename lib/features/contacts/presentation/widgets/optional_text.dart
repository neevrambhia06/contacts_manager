import 'package:flutter/material.dart';

/// A contact's field, or a muted dash if it has no value.
class OptionalText extends StatelessWidget {
  const OptionalText(
    this.text, {
    super.key,
    required this.missing,
    this.maxLines,
    this.style,
    this.textAlign,
  });

  final String? text;

  /// What a screen reader says instead of the dash.
  final String missing;

  /// Longer texts are cut off. Null shows all of the text.
  final int? maxLines;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if (text == null || text.isEmpty) {
      return Text(
        '—',
        semanticsLabel: missing,
        style: (style ?? const TextStyle()).copyWith(
          color: Theme.of(context).colorScheme.outline,
        ),
        textAlign: textAlign,
      );
    }
    return Text(
      text,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: style,
      textAlign: textAlign,
    );
  }
}
