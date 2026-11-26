const bdbName = 'Brown–Driver–Briggs (BDB)';
const bdbCredit = 'Open Scriptures Hebrew Bible Project · CC BY 4.0';

class BdbLexicon {
  BdbLexicon(Map<String, dynamic> data)
    : _articles = (data['articles'] as Map<String, dynamic>).map(
        (id, value) => MapEntry(id, (value as List).cast<String>()),
      ),
      _strong = (data['strong'] as Map<String, dynamic>).map(
        (id, value) => MapEntry(id, (value as List).cast<String>()),
      );

  final Map<String, List<String>> _articles;
  final Map<String, List<String>> _strong;
  static final _hebrewStrong = RegExp(r'^H0*([1-9]\d*)$', caseSensitive: false);

  Iterable<({String id, List<String> paragraphs})> lookup(String strong) sync* {
    final number = _hebrewStrong.firstMatch(strong.trim())?.group(1);
    for (final id in _strong[number] ?? const <String>[]) {
      yield (id: id, paragraphs: _articles[id]!);
    }
  }
}
