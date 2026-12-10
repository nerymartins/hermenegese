import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'library.dart' show normalize;

/// Quando verdadeiro, as palavras gregas do NT mostram na análise lexical
/// a "Morfologia da forma" e o "Significado" deste léxico personalizado.
/// Sem entrada no personalizado, vale o comportamento normal (UBS,
/// Strong, UHAL, Wikcionário); sem entrada em nenhuma fonte, o campo
/// fica oculto.
const bool customLexiconReplacesGreek = true;

/// Léxico analítico próprio, gerado por
/// `tools/prepare_lexico_personalizado.py` a partir da planilha.
///
/// - `morfologia`: código Robinson–Pierpont -> descrição em português
///   (coluna E da aba "Análise").
/// - `significados`: lema grego -> sentidos numerados
///   (coluna C da aba "Léxico").
class CustomLexicon {
  CustomLexicon._(this._morphology, this._meanings);

  static const asset = 'assets/custom/lexico_personalizado.json';

  static final empty = CustomLexicon._(const {}, const {});

  final Map<String, String> _morphology;
  final Map<String, String> _meanings;

  static Future<CustomLexicon> load() async {
    final data =
        jsonDecode(await rootBundle.loadString(asset)) as Map<String, dynamic>;
    final morphology = (data['morfologia'] as Map<String, dynamic>).map(
      (code, text) => MapEntry(code, text as String),
    );
    final meanings = <String, String>{
      for (final entry
          in (data['significados'] as Map<String, dynamic>).entries)
        normalize(entry.key): entry.value as String,
    };
    return CustomLexicon._(morphology, meanings);
  }

  /// Descrição da morfologia para um código Robinson–Pierpont.
  String? morphology(String code) => _morphology[code];

  /// Significados numerados do lema, ignorando acentos e maiúsculas.
  String? meaning(String lemma) => _meanings[normalize(lemma)];
}
