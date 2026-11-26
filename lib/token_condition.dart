import 'library.dart';

enum TokenField { form, lemma, strong, morphology }

bool hasWordPattern(String text) => text.contains(RegExp(r'[*?\[{]'));

RegExp wordPattern(String source) {
  final pattern = normalize(source);
  final expression = StringBuffer('^');
  for (var i = 0; i < pattern.length; i++) {
    final char = pattern[i];
    if (char == '*' || char == '?') {
      expression.write(char == '*' ? '.*' : '.');
    } else if (char == '[' || char == '{') {
      final end = pattern.indexOf(char == '[' ? ']' : '}', i + 1);
      if (end <= i + 1) {
        throw const FormatException(
          'Feche o conjunto de caracteres do curinga.',
        );
      }
      final members = pattern.substring(i + 1, end);
      final alternatives = RegExp(r'[^-]-[^-]|.', unicode: true)
          .allMatches(members)
          .map((m) {
            final item = m[0]!;
            return char == '[' && item.length == 3 && item[1] == '-'
                ? '[${RegExp.escape(item[0])}-${RegExp.escape(item[2])}]'
                : RegExp.escape(item);
          });
      expression.write('(?:${alternatives.join('|')})');
      i = end;
    } else {
      expression.write(RegExp.escape(char));
    }
  }
  expression.write(r'$');
  return RegExp(expression.toString(), unicode: true);
}

class TokenCondition {
  TokenCondition(this.field, String pattern) : _matcher = wordPattern(pattern);

  final TokenField field;
  final RegExp _matcher;

  bool matches(({String form, Word? word}) token) {
    if (field == TokenField.morphology) {
      return token.word?.morphologyKeys.any(_matcher.hasMatch) ?? false;
    }
    final value = switch (field) {
      TokenField.form => normalize(token.form),
      TokenField.lemma => token.word?.lemmaKey,
      TokenField.strong => token.word?.strong.toLowerCase(),
      TokenField.morphology => null,
    };
    return value != null && value.isNotEmpty && _matcher.hasMatch(value);
  }
}
