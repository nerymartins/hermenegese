import 'book_names.dart';
import 'library.dart';

typedef _Address = ({int book, int? chapter, int? verse});
typedef _Range = ({_Address start, _Address end});

final _bookOrder = {
  for (final (i, name) in canonicalBibleBooks.indexed) normalize(name): i,
};
final _address = RegExp(r'^(.+?)\s+(\d+)(?::(\d+))?$');
final _shortAddress = RegExp(r'^(\d+)(?::(\d+))?$');

_Address? _resolve(String input, {_Address? after}) {
  final explicitBook = biblicalBook(input);
  if (explicitBook != null) {
    return (
      book: _bookOrder[normalize(explicitBook)]!,
      chapter: null,
      verse: null,
    );
  }
  final match = _address.firstMatch(input);
  if (match != null) {
    final book = biblicalBook(match[1]!);
    final chapter = int.tryParse(match[2]!);
    final verse = int.tryParse(match[3] ?? '');
    if (book != null &&
        chapter != null &&
        chapter > 0 &&
        (match[3] == null || (verse != null && verse > 0))) {
      return (
        book: _bookOrder[normalize(book)]!,
        chapter: chapter,
        verse: verse,
      );
    }
  }
  final short = _shortAddress.firstMatch(input);
  if (after == null || short == null) return null;
  final number = int.tryParse(short[1]!);
  final verse = int.tryParse(short[2] ?? '');
  if (number == null ||
      number < 1 ||
      (short[2] != null && (verse == null || verse < 1))) {
    return null;
  }
  if (after.verse != null && short[2] == null) {
    return (book: after.book, chapter: after.chapter, verse: number);
  }
  return (book: after.book, chapter: number, verse: verse);
}

int _compare(_Address a, _Address b, {required bool upper}) {
  final book = a.book.compareTo(b.book);
  if (book != 0) return book;
  final chapter = a.chapter!.compareTo(b.chapter ?? (upper ? a.chapter! : 0));
  if (chapter != 0) return chapter;
  return a.verse!.compareTo(b.verse ?? (upper ? a.verse! : 0));
}

class SearchLimits {
  SearchLimits._(this.source, this._ranges);
  final String source;
  final List<_Range> _ranges;

  factory SearchLimits.parse(String source) {
    final ranges = <_Range>[];
    for (final segment in source.split(';')) {
      final input = normalize(segment);
      final preset = switch (input) {
        'at' || 'ot' => 'gen-mal',
        'nt' => 'mat-rev',
        'gosp' || 'evangelhos' => 'mat-joh',
        _ => input,
      };
      final pieces = preset.split(RegExp(r'\s*[-–—]\s*'));
      final start = _resolve(pieces.first);
      final end = pieces.length == 1 || start == null
          ? start
          : _resolve(pieces.last, after: start);
      if (start == null ||
          end == null ||
          pieces.length > 2 ||
          _compare(
                (
                  book: start.book,
                  chapter: start.chapter ?? 0,
                  verse: start.verse ?? 0,
                ),
                end,
                upper: true,
              ) >
              0) {
        throw FormatException('Limite inválido: ${segment.trim()}.');
      }
      ranges.add((start: start, end: end));
    }
    return SearchLimits._(source, ranges);
  }

  bool contains(Verse verse) {
    final address = verse.address;
    if (address == null) return false;
    final book = _bookOrder[normalize(address[1]!)];
    final chapter = int.tryParse(address[2]!);
    final number = int.tryParse(address[3]!);
    if (book == null || chapter == null || number == null) return false;
    final value = (book: book, chapter: chapter, verse: number);
    return _ranges.any(
      (range) =>
          _compare(value, range.start, upper: false) >= 0 &&
          _compare(value, range.end, upper: true) <= 0,
    );
  }
}
