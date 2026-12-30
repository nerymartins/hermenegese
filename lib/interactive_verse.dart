import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:material_ui/material_ui.dart';

import 'library.dart';
import 'script_typography.dart';
import 'search_command.dart';
import 'word_matching.dart';
import 'verse_quote.dart';

const matchStyle = TextStyle(
  backgroundColor: Color(0xffffeb3b),
  color: Color(0xff17253a),
);

InlineSpan verseExcerpt(String text, List<HitRange> hits) =>
    originalScriptTypography(_verseExcerpt(text, hits));

TextSpan _verseExcerpt(String text, List<HitRange> hits) {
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
    this.onWord,
    required this.editionCode,
    this.hits = const [],
    required this.onSearch,
    this.originalHebrew,
    this.quotation,
    this.keywordSearchOnly = false,
  });

  final Verse verse;
  final bool rtl;
  final String editionCode;
  final TextStyle style;
  final void Function(Word word, {required bool tapped})? onWord;
  final VerseQuotation? quotation;
  final bool keywordSearchOnly;
  final List<HitRange> hits;
  final ValueChanged<String> onSearch;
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
          annotation < words.length && words[annotation].start <= surface.start
          ? words[annotation].word
          : null;
      interactiveWords.add((
        start: surface.start,
        end: surface.end,
        word: word,
      ));
    }
    for (final entry in interactiveWords) {
      final word = entry.word;
      if (word == null) continue;
      taps[entry.start] = TapGestureRecognizer()
        ..onTap = () {
          inspectTimer?.cancel();
          inspectTimer = Timer(kDoubleTapTimeout, () {
            if (mounted) widget.onWord?.call(word, tapped: true);
          });
        };
      enters[word] = (_) => widget.onWord?.call(word, tapped: false);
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

  PointerDownEvent? previousTap;
  final tapClock = Stopwatch()..start();
  Duration? previousTapTime;

  RenderEditable? findEditable(RenderObject? render) {
    if (render is RenderEditable) return render;
    RenderEditable? editable;
    render?.visitChildren((child) => editable ??= findEditable(child));
    return editable;
  }

  void trackDoubleTap(BuildContext context, PointerDownEvent event) {
    if (event.buttons != kPrimaryButton) return;
    final previous = previousTap;
    final elapsed = previousTapTime == null
        ? null
        : tapClock.elapsed - previousTapTime!;
    previousTap = event;
    previousTapTime = tapClock.elapsed;
    if (previous == null ||
        elapsed == null ||
        elapsed > kDoubleTapTimeout ||
        elapsed < kDoubleTapMinTime ||
        event.kind != previous.kind ||
        (previous.position - event.position).distance > kDoubleTapSlop)
      return;
    final editable = findEditable(context.findRenderObject());
    if (editable == null) return;
    final offset = editable.getPositionForPoint(event.position).offset;
    final text = widget.verse.text;
    final marker = interactiveWords
        .where((marker) => offset >= marker.start && offset < marker.end)
        .firstOrNull;
    if (marker == null) return;
    previousTap = null;
    previousTapTime = null;
    inspectTimer?.cancel();
    final surface = text.substring(marker.start, marker.end);
    // BibleWorks: duplo clique coloca '.<lema>' na linha de comando e
    // busca todas as flexões do lema — não a forma de superfície.
    final lemma = marker.word?.lemma ?? '';
    var term = '';
    if (lemma.isNotEmpty) {
      term = widget.rtl
          ? hebrewLetters(lemma)
          : normalize(lemma)
                .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');
    }
    if (term.isEmpty) {
      final letters = widget.rtl ? hebrewLetters(surface) : '';
      term = letters.isEmpty ? surface : letters;
    }
    final prefix = RegExp(r'^\d+$').hasMatch(term) ? '/' : '.';
    scheduleMicrotask(() {
      inspectTimer?.cancel();
      if (mounted) widget.onSearch('$prefix$term');
    });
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
      quotation:
          widget.quotation ??
          VerseQuotation([widget.verse], widget.editionCode),
      keywordSearchOnly: widget.keywordSearchOnly,
      onSearch: widget.onSearch,
      builder: (onSelectionChanged, contextMenuBuilder) => Builder(
        builder: (context) => Listener(
          onPointerDown: (event) => trackDoubleTap(context, event),
          child: SelectableText.rich(
            originalScriptTypography(TextSpan(children: spans)),
            textDirection: widget.rtl ? TextDirection.rtl : TextDirection.ltr,
            style: widget.style,
            onSelectionChanged: onSelectionChanged,
            contextMenuBuilder: contextMenuBuilder,
          ),
        ),
      ),
    );
  }
}
