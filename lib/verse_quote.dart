import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'book_names.dart';
import 'library.dart';
import 'word_matching.dart';

class VerseQuotation {
  VerseQuotation(
    this.verses,
    this.edition, {
    this.referenceOverride,
    this.credit,
  });
  final List<Verse> verses;
  final String edition;
  final String? referenceOverride;
  final String? credit;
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
    final citation = '“$quote” (${referenceOverride ?? reference} $edition)';
    return credit == null || credit!.isEmpty ? citation : '$citation\n$credit';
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
    this.keywordSearchOnly = false,
  });
  final VerseQuotation quotation;
  final ValueChanged<String>? onSearch;
  final bool keywordSearchOnly;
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

  ({int pointer, TextSelection selection})? secondarySelection;

  bool validSelection(TextSelection value) =>
      value.isValid &&
      !value.isCollapsed &&
      value.end <= widget.quotation.text.length &&
      value.textInside(widget.quotation.text).trim().isNotEmpty;

  List<String> selectedWords(String text) =>
      surfaceWords.allMatches(text).map((match) => match[0]!).toList();

  String wordCommand(String word) =>
      '${RegExp(r'^\d+$').hasMatch(word) ? '/' : '.'}$word';

  Future<void> showMouseMenu(Offset point, TextSelection selected) async {
    if (!mounted || !validSelection(selected)) return;
    ContextMenuController.removeAny();
    final quotation = widget.quotation;
    final search = widget.onSearch;
    final words = selectedWords(selected.textInside(quotation.text));
    final navigator = Navigator.of(context);
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final anchor = RelativeRect.fromSize(
      Rect.fromPoints(
        overlay.globalToLocal(point),
        overlay.globalToLocal(point),
      ),
      overlay.size,
    );
    final action = await showMenu<bool>(
      context: context,
      position: anchor,
      items: [
        const PopupMenuItem(value: false, child: Text('Copiar')),
        if (search != null && words.isNotEmpty)
          PopupMenuItem(
            value: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Pesquisar na linha de comando'),
                if (words.length > 1) const Icon(Icons.chevron_right),
              ],
            ),
          ),
      ],
    );
    if (!mounted || action == null) return;
    if (!action) {
      await quotation.copy(selected);
      return;
    }
    if (words.length == 1 || widget.keywordSearchOnly) {
      search?.call(
        widget.keywordSearchOnly
            ? '.${words.join(' ')}'
            : wordCommand(words.single),
      );
      return;
    }
    final prefix = await showMenu<String>(
      context: context,
      position: anchor,
      constraints: const BoxConstraints(minWidth: 240, maxWidth: 330),
      items: const [
        PopupMenuItem(value: "'", child: Text('Pesquisar sequência exata')),
        PopupMenuItem(
          value: '/',
          child: Text('Pesquisar uma ou ambas as palavras'),
        ),
        PopupMenuItem(
          value: '.',
          child: Text('Pesquisar ambas as palavras em qualquer ordem'),
        ),
      ],
    );
    if (mounted && prefix != null) search?.call('$prefix${words.join(' ')}');
  }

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
    child: Listener(
      onPointerDown: (event) {
        if (event.buttons & kSecondaryMouseButton != 0) {
          secondarySelection = (pointer: event.pointer, selection: selection);
        }
      },
      onPointerCancel: (_) => secondarySelection = null,
      onPointerUp: (event) {
        final captured = secondarySelection;
        if (captured == null || captured.pointer != event.pointer) return;
        secondarySelection = null;
        // Let the platform's selection gesture finish before opening our menu.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showMouseMenu(event.position, captured.selection);
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      },
      child: widget.builder((value, _) => selection = value, buildMenu),
    ),
  );

  Widget buildMenu(BuildContext context, EditableTextState state) {
    final selected = state.textEditingValue.selection;
    if (!selected.isValid || selected.isCollapsed)
      return const SizedBox.shrink();

    final words = selectedWords(
      selected.textInside(state.textEditingValue.text),
    );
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
                        if (words.length > 1 && !widget.keywordSearchOnly) {
                          update(() => showOptions = true);
                        } else {
                          submit(
                            widget.keywordSearchOnly
                                ? '.'
                                : (RegExp(r'^\d+$').hasMatch(query)
                                      ? '/'
                                      : '.'),
                          );
                        }
                      },
                      child: Text(
                        words.length > 1 && !widget.keywordSearchOnly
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
