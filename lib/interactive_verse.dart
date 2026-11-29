import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'library.dart';
import 'word_matching.dart';

const matchStyle = TextStyle(
  backgroundColor: Color(0xffffe59a),
  fontWeight: FontWeight.w700,
);

InlineSpan verseExcerpt(String text, WordWildcard wildcard) {
  final hits = wildcard.matchingWords(text).toList();
  if (hits.isEmpty) return TextSpan(text: text);
  final tokens = surfaceWords.allMatches(text).toList();
  final first = tokens.indexWhere((token) => token.start == hits.first.start);
  final start = tokens[(first - 2).clamp(0, first)].start;
  final spans = <InlineSpan>[if (start > 0) const TextSpan(text: '… ')];
  var cursor = start;
  for (final hit in hits) {
    if (hit.start > cursor)
      spans.add(TextSpan(text: text.substring(cursor, hit.start)));
    spans.add(TextSpan(text: hit.group(0), style: matchStyle));
    cursor = hit.end;
  }
  spans.add(TextSpan(text: text.substring(cursor)));
  return TextSpan(children: spans);
}

class InteractiveVerse extends StatefulWidget {
  const InteractiveVerse({
    super.key,
    required this.verse,
    required this.rtl,
    required this.style,
    required this.onWord,
    this.wildcard,
    this.onHebrewSearch,
    this.originalHebrew,
  });

  final Verse verse;
  final bool rtl;
  final TextStyle style;
  final void Function(Word word, {required bool tapped}) onWord;
  final WordWildcard? wildcard;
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
    final markers = [
      ...interactiveWords,
      if (interactiveWords.isEmpty)
        if (widget.wildcard case final wildcard?)
          for (final hit in wildcard.matchingWords(text))
            (start: hit.start, end: hit.end, word: null),
    ];
    var cursor = 0;
    for (final marker in markers) {
      if (marker.start > cursor)
        spans.add(TextSpan(text: text.substring(cursor, marker.start)));
      final surface = text.substring(marker.start, marker.end);
      final word = marker.word;
      spans.add(
        TextSpan(
          text: surface,
          style: widget.wildcard?.matches(surface) == true ? matchStyle : null,
          recognizer: taps[marker.start],
          onEnter: word == null ? null : enters[word],
          mouseCursor: taps.containsKey(marker.start)
              ? SystemMouseCursors.click
              : null,
        ),
      );
      cursor = marker.end;
    }
    spans.add(TextSpan(text: text.substring(cursor)));
    return SelectableText.rich(
      TextSpan(children: spans),
      textDirection: widget.rtl ? TextDirection.rtl : TextDirection.ltr,
      style: widget.style,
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
