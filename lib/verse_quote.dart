import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'book_names.dart';
import 'library.dart';
import 'word_matching.dart';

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
    this.onSearch,
  });
  final VerseQuotation quotation;
  final ValueChanged<String>? onSearch;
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
    child: widget.builder((value, _) => selection = value, buildMenu),
  );

  Widget buildMenu(BuildContext context, EditableTextState state) {
    final selected = state.textEditingValue.selection;
    if (!selected.isValid || selected.isCollapsed)
      return const SizedBox.shrink();

    final words = surfaceWords
        .allMatches(selected.textInside(state.textEditingValue.text))
        .map((match) => match[0]!)
        .toList();
    final search = widget.onSearch;
    final query = words.join(' ');
    void copy() {
      widget.quotation.copy(selected);
      state.hideToolbar();
    }

    void submit(String prefix) {
      state.hideToolbar();
      search?.call('$prefix$query');
    }

    final anchors = state.contextMenuAnchors;
    var showOptions = false;
    const padding = EdgeInsets.symmetric(horizontal: 12);
    return TextFieldTapRegion(
      child: StatefulBuilder(
        builder: (context, update) => showOptions
            ? DesktopTextSelectionToolbar(
                anchor: anchors.primaryAnchor,
                children: [
                  ListTile(
                    dense: true,
                    onTap: () => submit("'"),
                    title: const Text('Pesquisar sequência exata'),
                  ),
                  ListTile(
                    dense: true,
                    onTap: () => submit('/'),
                    title: const Text('Pesquisar uma ou ambas as palavras'),
                  ),
                  ListTile(
                    dense: true,
                    onTap: () => submit('.'),
                    title: const Text(
                      'Pesquisar ambas as palavras em qualquer ordem',
                    ),
                  ),
                ],
              )
            : TextSelectionToolbar(
                anchorAbove: anchors.primaryAnchor,
                anchorBelow: anchors.secondaryAnchor ?? anchors.primaryAnchor,
                children: [
                  TextSelectionToolbarTextButton(
                    padding: padding,
                    onPressed: copy,
                    child: const Text('Copiar'),
                  ),
                  if (search != null && words.isNotEmpty)
                    TextSelectionToolbarTextButton(
                      padding: padding,
                      onPressed: () {
                        if (words.length > 1) {
                          update(() => showOptions = true);
                        } else {
                          submit(RegExp(r'^\d+$').hasMatch(query) ? '/' : '.');
                        }
                      },
                      child: Text(
                        words.length > 1
                            ? 'Pesquisar na linha de comando ›'
                            : 'Pesquisar na linha de comando',
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
