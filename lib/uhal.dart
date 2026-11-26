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

  UhalEntry? lookup(String strong) {
    final number = _hebrewStrong.firstMatch(strong.trim())?.group(1);
    return number == null ? null : _entries[number];
  }
}
