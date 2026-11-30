import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'library.dart';
import 'search_command.dart';
import 'word_matching.dart';
import 'verse_quote.dart';

const matchStyle = TextStyle(
  backgroundColor: Color(0xffffeb3b),
  color: Color(0xff17253a),
);

InlineSpan verseExcerpt(String text, List<HitRange> hits) {
  if (hits.isEmpty) return TextSpan(text: text);
  final leading = surfaceWords
      .allMatches(text)
      .takeWhile((token) => token.start < hits.first.start)
      .toList();
  final start = leading.length <= 2 ? 0 : leading[leading.length - 2].start;
  return TextSpan(
    children: [
      if (start > 0) const TextSpan(text: '… '),
      ...highlightSpans(text, start, text.length, hits),
    ],
  );
}

Iterable<TextSpan> highlightSpans(
  String text,
  int start,
  int end,
  List<HitRange> hits,
) sync* {
  var cursor = start;
  for (final hit in hits) {
    if (hit.end <= cursor) continue;
    if (hit.start >= end) break;
    final hitStart = hit.start.clamp(cursor, end);
    final hitEnd = hit.end.clamp(hitStart, end);
    if (hitStart > cursor)
      yield TextSpan(text: text.substring(cursor, hitStart));
    yield TextSpan(text: text.substring(hitStart, hitEnd), style: matchStyle);
    cursor = hitEnd;
  }
  if (cursor < end) yield TextSpan(text: text.substring(cursor, end));
}

class InteractiveVerse extends StatefulWidget {
  const InteractiveVerse({
    super.key,
    required this.verse,
    required this.rtl,
    required this.style,
    required this.onWord,
    required this.editionCode,
    this.hits = const [],
    this.onHebrewSearch,
    this.originalHebrew,
  });

  final Verse verse;
  final bool rtl;
  final String editionCode;
  final TextStyle style;
  final void Function(Word word, {required bool tapped}) onWord;
  final List<HitRange> hits;
  final ValueChanged<String>? onHebrewSearch;
  final Verse? originalHebrew;

  @override
  State<InteractiveVerse> createState() => _InteractiveVerseState();
}

class _InteractiveVerseState extends State<InteractiveVerse> {
  final taps = <int, TapGestureRecognizer>{};
  late List<({int start, int end, Word? word})> interactiveWords;
  Timer? inspectTimer;
  final enters = <Word, void Function(PointerEnterEvent)>{};
  late List<AnnotatedWord> words;

  @override
  void initState() {
    super.initState();
    bind();
  }

  @override
  void didUpdateWidget(InteractiveVerse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.verse, widget.verse) ||
        !identical(oldWidget.originalHebrew, widget.originalHebrew)) {
      clearGestures();
      bind();
    }
  }

  void bind() {
    words = widget.originalHebrew != null
        ? alignHebrewTransliteration(widget.verse, widget.originalHebrew!)
        : mapAnnotatedWords(widget.verse);
    interactiveWords = [
      for (final entry in words)
        (start: entry.start, end: entry.end, word: entry.word as Word?),
    ];
    if (widget.onHebrewSearch != null) {
      // A maqqef joins adjacent words in the display. Each side remains an
      // independent written form for search, with its original annotation.
      var annotation = 0;
      interactiveWords = [];
      for (final surface in surfaceWords.allMatches(widget.verse.text)) {
        while (annotation < words.length &&
            words[annotation].end <= surface.start) {
          annotation++;
        }
        final word =
            annotation < words.length &&
                words[annotation].start <= surface.start
            ? words[annotation].word
            : null;
        interactiveWords.add((
          start: surface.start,
          end: surface.end,
          word: word,
        ));
      }
    }
    for (final entry in interactiveWords) {
      final word = entry.word;
      final letters = widget.onHebrewSearch == null
          ? ''
          : hebrewLetters(widget.verse.text.substring(entry.start, entry.end));
      if (letters.isNotEmpty) {
        taps[entry.start] = _HebrewTapRecognizer(
          onSearch: () {
            inspectTimer?.cancel();
            widget.onHebrewSearch?.call(letters);
          },
          onInspect: word == null
              ? null
              : () {
                  inspectTimer?.cancel();
                  inspectTimer = Timer(kDoubleTapTimeout, () {
                    if (mounted) widget.onWord(word, tapped: true);
                  });
                },
        );
      } else if (word != null) {
        taps[entry.start] = TapGestureRecognizer()
          ..onTap = () => widget.onWord(word, tapped: true);
      }
      if (word != null) {
        enters[word] = (_) => widget.onWord(word, tapped: false);
      }
    }
  }

  void clearGestures() {
    inspectTimer?.cancel();
    for (final tap in taps.values) {
      tap.dispose();
    }
    taps.clear();
    enters.clear();
  }

  @override
  void dispose() {
    clearGestures();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.verse.text;
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final marker in interactiveWords) {
      if (marker.start > cursor)
        spans.addAll(highlightSpans(text, cursor, marker.start, widget.hits));
      final word = marker.word;
      for (final part in highlightSpans(
        text,
        marker.start,
        marker.end,
        widget.hits,
      )) {
        spans.add(
          TextSpan(
            text: part.text,
            style: part.style,
            recognizer: taps[marker.start],
            onEnter: word == null ? null : enters[word],
            mouseCursor: taps.containsKey(marker.start)
                ? SystemMouseCursors.click
                : null,
          ),
        );
      }
      cursor = marker.end;
    }
    spans.addAll(highlightSpans(text, cursor, text.length, widget.hits));
    return QuotationSelection(
      quotation: VerseQuotation([widget.verse], widget.editionCode),
      builder: (onSelectionChanged, contextMenuBuilder) => SelectableText.rich(
        TextSpan(children: spans),
        textDirection: widget.rtl ? TextDirection.rtl : TextDirection.ltr,
        style: widget.style,
        onSelectionChanged: onSelectionChanged,
        contextMenuBuilder: contextMenuBuilder,
      ),
    );
  }
}

// SelectableText handles double-tap selection itself. Observe the second
// pointer down on the same span before the selection recognizer claims it.
class _HebrewTapRecognizer extends TapGestureRecognizer {
  _HebrewTapRecognizer({required this.onSearch, VoidCallback? onInspect}) {
    onTap = () {
      if (!_searching) onInspect?.call();
    };
  }

  final VoidCallback onSearch;
  PointerDownEvent? _previous;
  bool _searching = false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    final previous = _previous;
    _searching =
        previous != null &&
        event.kind == previous.kind &&
        event.timeStamp - previous.timeStamp >= kDoubleTapMinTime &&
        event.timeStamp - previous.timeStamp <= kDoubleTapTimeout &&
        (event.position - previous.position).distance <= kDoubleTapSlop;
    _previous = _searching ? null : event;
    super.addAllowedPointer(event);
    if (_searching) onSearch();
  }
}
