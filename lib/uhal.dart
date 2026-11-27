import 'word_matching.dart';

const uhalName = 'Unlocked Hebrew & Aramaic Lexicon (UHAL)';
const uhalCredit =
    'unfoldingWord e Door43 World Missions Community · CC BY-SA 4.0\n'
    'Original work available at https://door43.org/.';

typedef UhalEntry = ({String gloss, String text});

class UhalLexicon {
  UhalLexicon(Map<String, dynamic> data)
    : _entries = data.map((number, value) {
        final [String gloss, String text] = (value as List).cast<String>();
        return MapEntry(number, (gloss: gloss, text: text));
      });

  final Map<String, UhalEntry> _entries;
  static final _hebrewStrong = RegExp(r'^H0*([1-9]\d*)$', caseSensitive: false);

  static final _root = RegExp(r'^BDB Root:\s*([^\n]+)', multiLine: true);

  String? rootFor(String strong) {
    final entry = lookup(strong);
    if (entry == null) return null;
    final root = _root.firstMatch(entry.text)?.group(1);
    if (root == null || hebrewLetters(root).isEmpty) return null;
    return root;
  }

  Iterable<String> strongForRoot(String root) sync* {
    final key = hebrewLetters(root);
    if (key.isEmpty) return;
    for (final entry in _entries.entries) {
      final value = _root.firstMatch(entry.value.text)?.group(1);
      if (value != null && hebrewLetters(value) == key) yield 'H${entry.key}';
    }
  }

  UhalEntry? lookup(String strong) {
    final number = _hebrewStrong.firstMatch(strong.trim())?.group(1);
    return number == null ? null : _entries[number];
  }
}
