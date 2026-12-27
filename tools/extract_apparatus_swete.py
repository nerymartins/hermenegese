#!/usr/bin/env python3
"""Extract critical-apparatus entries from the archive.org OCR of
Swete, *The Old Testament in Greek According to the Septuagint*, vol. II
(identifier ``oldtestamentingr02swetuoft``), into the app's bundle format.

The djvu OCR interleaves each page's main text with its footnote
apparatus.  An entry looks like ``7 ws] pr ort AC | ...`` (verse number,
lemma, variant text and witnesses).  Page running heads give the book
(Greek uppercase name) and chapter (roman numeral).

Faithfulness gates -- an entry is kept only when ALL hold:
  * book and chapter come from a nearby running head fuzzy-matched to a
    known book name;
  * the verse exists in that book/chapter according to
    ``assets/corpora/lxx_versification.json.gz`` (so only books present
    in that mapping can be emitted);
  * the lemma is at least 60% Greek letters after accent stripping;
  * the variant text after ``]`` is non-empty.

Entries failing any gate are dropped, never repaired or invented.
Run:  python3 tools/extract_apparatus_swete.py <djvu.txt> <out.json.gz>
"""
import gzip
import json
import re
import sys
import unicodedata
from collections import Counter
from pathlib import Path

# Greek (accent-stripped, uppercase) -> (Portuguese canonical name,
# key prefix in lxx_versification.json.gz)
BOOKS = {
    'ΠΑΡΑΛΕΙΠΟΜΕΝΩΝ Α': ('1 Crônicas', '1 chronicles'),
    'ΠΑΡΑΛΕΙΠΟΜΕΝΩΝ Β': ('2 Crônicas', '2 chronicles'),
    'ΕΣΔΡΑΣ': ('Esdras', 'ezra'),
    'ΝΕΕΜΙΑΣ': ('Neemias', 'nehemiah'),
    'ΕΣΘΗΡ': ('Ester', 'esther'),
    'ΙΩΒ': ('Jó', 'job'),
    'ΨΑΛΜΟΙ': ('Salmos', 'psalms'),
    'ΠΑΡΟΙΜΙΑΙ': ('Provérbios', 'proverbs'),
    'ΕΚΚΛΗΣΙΑΣΤΗΣ': ('Eclesiastes', 'ecclesiastes'),
    'ΑΣΜΑΤΩΝ': ('Cântico dos Cânticos', 'song of solomon'),
    'ΑΣΜΑ': ('Cântico dos Cânticos', 'song of solomon'),
}

HEADER_BOOKS = sorted(BOOKS, key=len, reverse=True)

ROMAN_LOOKALIKES = str.maketrans({'Ι': 'I', 'Χ': 'X', 'Λ': 'L', 'Ϲ': 'C', 'Γ': 'C'})
ROMAN_VALUES = {'I': 1, 'V': 5, 'X': 10, 'L': 50, 'C': 100, 'D': 500, 'M': 1000}


def strip_accents(text):
    return ''.join(
        c for c in unicodedata.normalize('NFD', text)
        if unicodedata.category(c) != 'Mn'
    )


def parse_roman(token):
    token = token.translate(ROMAN_LOOKALIKES).upper()
    if not token or any(c not in ROMAN_VALUES for c in token):
        return None
    total = 0
    prev = 0
    for ch in reversed(token):
        value = ROMAN_VALUES[ch]
        total = total - value if value < prev else total + value
        prev = max(prev, value)
    return total if 1 <= total <= 151 else None


def levenshtein(a, b):
    if abs(len(a) - len(b)) > 2:
        return 99
    row = list(range(len(b) + 1))
    for i, ca in enumerate(a, 1):
        new = [i]
        for j, cb in enumerate(b, 1):
            new.append(min(row[j] + 1, new[j - 1] + 1, row[j - 1] + (ca != cb)))
        row = new
    return row[-1]


def header_book(line):
    """Return (portuguese, lxx_prefix, chapter) if line is a running head."""
    plain = strip_accents(line).upper()
    chapter = None
    for token in re.split(r'[^0-9A-Z\u0391-\u03a9]+', plain):
        if token:
            value = parse_roman(token)
            if value is not None and len(token) >= 1:
                chapter = value
                break
    if chapter is None:
        return None
    for greek in HEADER_BOOKS:
        if greek in plain:
            pt, prefix = BOOKS[greek]
            return pt, prefix, chapter
    # Fuzzy: OCR often mangles one or two letters of the book name.
    for greek in HEADER_BOOKS:
        for token in re.split(r'[^A-Z\u0391-\u03a9]+', plain):
            if token and levenshtein(token, greek) <= 2 and len(token) >= 4:
                pt, prefix = BOOKS[greek]
                return pt, prefix, chapter
    return None


KNOWN_LATIN = {
    'pr', 'om', 'coniung', 'coniungit', 'seqq', 'ver', 'sup', 'ras', 'scr',
    'mg', 'alt', 'al', 'ex', 'in', 'ab', 'ad', 'ante', 'post', 'supra',
    'infra', 'ita', 'sic', 'fort', 'dub', 'vid', 'cf', 'rell', 'cett',
    'edd', 'ms', 'mss', 'cod', 'codd', 'text', 'txt', 'em', 'et', 'sed',
    'non', 'nec', 'ubi', 'habet', 'habent', 'legitur', 'rest', 'restt',
    'improb', 'probat', 'c', 'seq', 'sq', 'vulg', 'hex', 'sy', 'sa',
}


def reading_plausible(reading):
    """Fraction of tokens that are Greek, known Latin apparatus words,
    witness sigla, or punctuation/digits.  OCR that transliterated the
    Greek small print into gibberish Latin fails this gate."""
    tokens = re.findall(r'[^\s\[\](){}/|]+', reading)
    if not tokens:
        return False
    good = 0
    for token in tokens:
        plain = strip_accents(token)
        if greek_ratio(token) >= 0.6:
            good += 1
        elif plain.lower() in KNOWN_LATIN:
            good += 1
        elif re.fullmatch(r'[A-Z0-9\*°#]{1,3}', plain):
            good += 1
        elif not any(c.isalpha() for c in plain):
            good += 1
    return good / len(tokens) >= 0.6


def greek_ratio(word):
    letters = [c for c in strip_accents(word) if c.isalpha()]
    if not letters:
        return 0.0
    greek = [c for c in letters if '\u0391' <= c.upper() <= '\u03c9']
    return len(greek) / len(letters)


def main():
    src, out = Path(sys.argv[1]), Path(sys.argv[2])
    repo = Path(__file__).resolve().parent.parent
    versification = json.loads(
        gzip.open(repo / 'assets/corpora/lxx_versification.json.gz', 'rt', encoding='utf-8').read()
    )
    max_verse = {}
    for key in versification:
        book, address = key.rsplit(' ', 1)
        chapter, verse = address.split(':')
        ref = (book, int(chapter), int(verse))
        max_verse[ref] = max(max_verse.get(ref, 0), int(verse))
    chapter_verses = {}
    for (book, chapter, verse) in max_verse:
        chapter_verses[(book, chapter)] = max(chapter_verses.get((book, chapter), 0), verse)

    # LXX address -> canonical (WLC) address, by inverting the mapping.
    # Swete numbers verses as the LXX does (e.g. Psalm 71 = Hebrew 72);
    # the app addresses verses canonically, so convert when possible.
    lxx_to_canonical = {}
    for canonical, targets in versification.items():
        for target in targets if isinstance(targets, list) else [targets]:
            lxx_to_canonical[target] = canonical

    EN_TO_PT = {
        '1 chronicles': '1 Crônicas', '2 chronicles': '2 Crônicas',
        'ezra': 'Esdras', 'nehemiah': 'Neemias', 'esther': 'Ester',
        'job': 'Jó', 'psalms': 'Salmos', 'proverbs': 'Provérbios',
        'ecclesiastes': 'Eclesiastes', 'song of solomon': 'Cântico dos Cânticos',
        '1 samuel': '1 Samuel', '2 samuel': '2 Samuel',
        '1 kings': '1 Reis', '2 kings': '2 Reis',
    }

    def canonical_reference(prefix, chapter, verse):
        lxx_key = f'{prefix} {chapter}:{verse}'
        canonical = lxx_to_canonical.get(lxx_key)
        if canonical:
            cbook, caddress = canonical.rsplit(' ', 1)
            pt = EN_TO_PT.get(cbook)
            if pt:
                return f'{pt} {caddress}'
        return None

    lines = src.read_text(encoding='utf-8', errors='ignore').split('\n')
    notes, index = [], {}
    seen = set()
    book = prefix = chapter = None
    header_line = -10**9
    rejected = Counter()

    entry_re = re.compile(r'(?<!\d)(\d{1,3})\s+([^\s\]\[|]{1,30})\]\s*([^\|]*)')

    for number, line in enumerate(lines):
        head = header_book(line) if len(line.strip()) <= 45 else None
        if head:
            pt, prefix, chapter = head
            book = pt
            header_line = number
            continue
        if book is None or number - header_line > 160:
            continue
        for match in entry_re.finditer(line):
            verse = int(match.group(1))
            lemma = match.group(2).strip()
            reading = re.sub(r'\s+', ' ', match.group(3)).strip()
            limit = chapter_verses.get((prefix, chapter), 0)
            if not (1 <= verse <= limit):
                rejected['verse-out-of-range'] += 1
                continue
            if len(lemma) < 2 or greek_ratio(lemma) < 0.6:
                rejected['lemma-not-greek'] += 1
                continue
            if len(reading) < 2:
                rejected['empty-reading'] += 1
                continue
            if not reading_plausible(reading):
                rejected['reading-ocr-garble'] += 1
                continue
            reference = canonical_reference(prefix, chapter, verse) or f'{book} {chapter}:{verse}'
            key = (reference, lemma, reading)
            if key in seen:
                continue
            seen.add(key)
            index.setdefault(reference, []).append(len(notes))
            notes.append([
                reference, 0, '', lemma,
                [['Swete (OCR)', reading, '']],
                False,
            ])

    bundle = {
        'notes': notes,
        'index': index,
        'variants': {},
        'witnesses': {},
        'metadata': {
            'edition': 'Swete · The Old Testament in Greek According to the Septuagint (vol. II)',
            'source': 'archive.org oldtestamentingr02swetuoft (djvu OCR)',
            'method': 'tools/extract_apparatus_swete.py (strict gates; see script)',
            'notes': len(notes),
            'verses': len(index),
            'rejected': dict(rejected),
        },
    }
    with gzip.open(out, 'wt', encoding='utf-8') as fh:
        json.dump(bundle, fh, ensure_ascii=False)
    print(f'wrote {out}: {len(notes)} notes, {len(index)} verses, rejected={dict(rejected)}')


if __name__ == '__main__':
    main()
