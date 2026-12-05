import 'package:material_ui/material_ui.dart';

const originalScriptFont = 'Tinos';
final _originalScript = RegExp(
  r'(?:[\u0370-\u03ff\u1f00-\u1fff\u0590-\u05ff\ufb1d-\ufb4f]\p{M}*)+',
  unicode: true,
);

/// Keep each original-script letter together with its combining marks.
TextSpan originalScriptTypography(TextSpan span) {
  final text = span.text ?? '';
  final matches = _originalScript.allMatches(text);
  final children = span.children;
  if (matches.isEmpty && children == null) return span;

  TextSpan segment(String value, {required bool original}) => TextSpan(
    text: value,
    style: original
        ? (span.style ?? const TextStyle()).copyWith(
            fontFamily: originalScriptFont,
          )
        : span.style,
    recognizer: span.recognizer,
    mouseCursor: span.mouseCursor,
    onEnter: span.onEnter,
    onExit: span.onExit,
    locale: span.locale,
    spellOut: span.spellOut,
  );

  if (matches.isEmpty) {
    return TextSpan(
      text: span.text,
      style: span.style,
      recognizer: span.recognizer,
      mouseCursor: span.mouseCursor,
      onEnter: span.onEnter,
      onExit: span.onExit,
      semanticsLabel: span.semanticsLabel,
      locale: span.locale,
      spellOut: span.spellOut,
      children: children!.map(_styleInline).toList(),
    );
  }

  final spans = <InlineSpan>[];
  var cursor = 0;
  for (final match in matches) {
    if (cursor < match.start) {
      spans.add(segment(text.substring(cursor, match.start), original: false));
    }
    spans.add(segment(match[0]!, original: true));
    cursor = match.end;
  }
  if (cursor < text.length) {
    spans.add(segment(text.substring(cursor), original: false));
  }
  if (children != null) spans.addAll(children.map(_styleInline));
  return TextSpan(
    style: span.style,
    children: spans,
    semanticsLabel: span.semanticsLabel,
  );
}

InlineSpan _styleInline(InlineSpan span) =>
    span is TextSpan ? originalScriptTypography(span) : span;

Widget originalScriptText(String text, {TextStyle? style}) =>
    _originalScript.hasMatch(text)
    ? Text.rich(originalScriptTypography(TextSpan(text: text)), style: style)
    : Text(text, style: style);

Widget originalScriptSelectable(
  String text, {
  TextStyle? style,
  TextDirection? textDirection,
}) => _originalScript.hasMatch(text)
    ? SelectableText.rich(
        originalScriptTypography(TextSpan(text: text)),
        style: style,
        textDirection: textDirection,
      )
    : SelectableText(text, style: style, textDirection: textDirection);
