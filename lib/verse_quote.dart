import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'book_names.dart';
import 'library.dart';

class VerseQuotation {
  VerseQuotation(this.verses, this.edition);
  final List<Verse> verses;
  final String edition;
  late final String text = verses.map((verse) => verse.text).join(' ');
  late final List<({int start, int end, Verse verse})> _spans = _verseSpans();

  List<({int start, int end, Verse verse})> _verseSpans() {
    var offset = 0;
    final spans = <({int start, int end, Verse verse})>[];
    for (final verse in verses) {
      final end = offset + verse.text.length;
      spans.add((start: offset, end: end, verse: verse));
      offset = end + 1;
    }
    return spans;
  }

  String? format([TextSelection? selection]) {
    if (verses.isEmpty) return null;
    final start = selection?.start ?? 0;
    final end = selection?.end ?? text.length;
    if (start < 0 || end > text.length || start >= end) return null;
    final part = text
        .substring(start, end)
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    if (part.isEmpty) return null;
    final included = _spans.where(
      (span) =>
          span.start < end &&
          span.end > start &&
          text
              .substring(
                span.start.clamp(start, end),
                span.end.clamp(start, end),
              )
              .trim()
              .isNotEmpty,
    );
    final first = included.first.verse;
    final last = included.last.verse;
    final address = first.address;
    final tail = last.address;
    var reference = first.reference;
    if (address != null && tail != null) {
      reference = '${citationBookCode(first.book)} ${address[2]}:${address[3]}';
      if (first != last) {
        final end = tail[2] == address[2] ? tail[3] : '${tail[2]}:${tail[3]}';
        reference = '$reference–$end';
      }
    }
    final quote =
        end >= included.last.end && part.endsWith('.') && !part.endsWith('..')
        ? part.substring(0, part.length - 1)
        : part;
    return '“$quote” ($reference $edition)';
  }

  Future<void> copy([TextSelection? selection]) async {
    final citation = format(selection);
    if (citation != null)
      await Clipboard.setData(ClipboardData(text: citation));
  }
}

class QuotationSelection extends StatefulWidget {
  const QuotationSelection({
    super.key,
    required this.quotation,
    required this.builder,
  });
  final VerseQuotation quotation;
  final Widget Function(
    SelectionChangedCallback,
    EditableTextContextMenuBuilder,
  )
  builder;

  @override
  State<QuotationSelection> createState() => _QuotationSelectionState();
}

class _QuotationSelectionState extends State<QuotationSelection> {
  TextSelection selection = const TextSelection.collapsed(offset: -1);

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      CopySelectionTextIntent: CallbackAction<CopySelectionTextIntent>(
        onInvoke: (intent) {
          widget.quotation.copy(selection);
          return null;
        },
      ),
    },
    child: widget.builder(
      (value, _) => selection = value,
      (context, state) => AdaptiveTextSelectionToolbar.buttonItems(
        anchors: state.contextMenuAnchors,
        buttonItems: [
          for (final item in state.contextMenuButtonItems)
            if (item.type == ContextMenuButtonType.copy)
              ContextMenuButtonItem(
                type: ContextMenuButtonType.copy,
                onPressed: () {
                  widget.quotation.copy(state.textEditingValue.selection);
                  state.hideToolbar();
                },
              )
            else
              item,
          ContextMenuButtonItem(
            label: 'Copiar texto inteiro com referência',
            onPressed: () {
              widget.quotation.copy();
              state.hideToolbar();
            },
          ),
        ],
      ),
    ),
  );
}
