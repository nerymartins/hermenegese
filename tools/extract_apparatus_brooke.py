#!/usr/bin/env python3
"""Extract the Brooke-McLean critical apparatus (archive.org OCR) for
3-4 Kingdoms and 1-2 Chronicles into the app's bundle format.

Files: ``p1oldtestamentin02broouoft`` (3-4 Kingdoms) and
``p3oldtestamentin02broouoft`` (1-2 Chronicles).  Page running heads give
the book (ΒΑΣΙΛΕΙΩΝ Γ/Δ, ΠΑΡΑΛΕΙΠΟΜΕΝΩΝ Α/Β); the chapter is tracked by
verse-number resets to 1 in the main text; apparatus entries look like
``9 εθυσιασεν] εθυσιαΐζεν ...`` (verse, lemma, variant + witnesses).

Faithfulness gates -- an entry is kept only when ALL hold:
  * (LXX book, chapter, verse) exists in the LXX side of
    ``assets/corpora/lxx_versification.json.gz``;
  * the lemma is at least 60% Greek letters after accent stripping;
  * the lemma's first word (accent-stripped) occurs in the main-text
    block immediately preceding the apparatus, or the verse number
    occurs in that block.
References are converted LXX -> canonical via the inverse versification
mapping (3 Kingdoms 20 = 1 Reis 21, etc.).

Run:  python3 tools/extract_apparatus_brooke.py <kings.txt> <chron.txt> <out.json.gz>
"""
import gzip
import json
import re
import sys
import unicodedata
from collections import Counter
from pathlib import Path

# stripped header fragment -> (lxx book name in versification, pt canonical fallback)
BOOK_HEADS = [
    ('ΒΑΣΙΛΕΙΩΝ Γ', '1 kings', '1 Reis'),
    ('ΒΑΣΙΛΕΙΩΝ Δ', '2 kings', '2 Reis'),
    ('ΠΑΡΑΛΕΙΠΟΜΕΝΩΝ Α', '1 chronicles', '1 Crônicas'),
    ('ΠΑΡΑΛΕΙΠΟΜΕΝΩΝ Β', '2 chronicles', '2 Crônicas'),
    ('ΠΑΡΑΛΕΙΠΟΜΕΝΩΝΑ', '1 chronicles', '1 Crônicas'),
    ('ΠΑΡΑΛΕΙΠΟΜΕΝΩΝΒ', '2 chronicles', '2 Crônicas'),
]
EN_TO_PT = {
    '1 kings': '1 Reis', '2 kings': '2 Reis',
    '1 chronicles': '1 Crônicas', '2 chronicles': '2 Crônicas',
}
KNOWN_LATIN = {'pr', 'om', 'add', 'sup', 'ras', 'scr', 'mg', 'rell', 'omn',
               'sub', 'uid', 'post', 'ante', 'coniung', 'seqq', 'vid', 'cf',
               'ed', 'edd', 'text', 'male', 'bene', ' fort', 'dub'}
ENTRY_RE = re.compile(r'(?<!\d)(\d{1,3})\s+([^\s\]\[|]{1,30})\]\s*([^\|]*)')
INT_RE = re.compile(r'(?<!\d)(\d{1,3})(?!\d)')


def strip_accents(text):
    return ''.join(
        c for c in unicodedata.normalize('NFD', text)
        if unicodedata.category(c) != 'Mn'
    )


def greek_ratio(word):
    letters = [c for c in strip_accents(word) if c.isalpha()]
    if not letters:
        return 0.0
    greek = [c for c in letters if '\u0391' <= c.upper() <= '\u03c9']
    return len(greek) / len(letters)


def main():
    *sources, out = [Path(p) for p in sys.argv[1:]]
    repo = Path(__file__).resolve().parent.parent
    versification = json.loads(
        gzip.open(repo / 'assets/corpora/lxx_versification.json.gz', 'rt', encoding='utf-8').read()
    )
    lxx_to_canonical = {}
    for canonical, targets in versification.items():
        for target in targets if isinstance(targets, list) else [targets]:
            lxx_to_canonical[target] = canonical

    notes, index = [], {}
    seen = set()
    rejected = Counter()

    for src in sources:
        lines = src.read_text(encoding='utf-8', errors='ignore').split('\n')
        lxx_book = pt_fallback = None
        chapter = 1
        last_text_verse = 0
        text_words = set()
        text_numbers = set()
        in_apparatus = False

        for line in lines:
            plain = strip_accents(line).upper()
            head_hit = next((b for b in BOOK_HEADS if b[0] in plain), None)
            if head_hit and len(line.strip()) <= 40:
                _, lxx_book, pt_fallback = head_hit
                chapter = 1
                last_text_verse = 0
                text_words, text_numbers = set(), set()
                in_apparatus = False
                continue
            if lxx_book is None:
                continue
            is_apparatus_line = (']' in line) or bool(ENTRY_RE.search(line))
            if is_apparatus_line:
                in_apparatus = True
            else:
                if in_apparatus:
                    text_words, text_numbers = set(), set()
                    in_apparatus = False
                for token in INT_RE.findall(line):
                    value = int(token)
                    if value == 1 and last_text_verse >= 4:
                        chapter += 1
                    if 1 <= value <= 200:
                        last_text_verse = value
                        text_numbers.add(value)
                for word in re.findall(r'[^\W\d_]+', strip_accents(line).lower(), flags=re.UNICODE):
                    text_words.add(word)
                continue

            for match in ENTRY_RE.finditer(line):
                verse = int(match.group(1))
                lemma = match.group(2).strip()
                reading = re.sub(r'\s+', ' ', match.group(3)).strip()
                lxx_key = f'{lxx_book} {chapter}:{verse}'
                canonical = lxx_to_canonical.get(lxx_key)
                if canonical is None:
                    rejected['no-lxx-verse'] += 1
                    continue
                cbook, caddress = canonical.rsplit(' ', 1)
                pt_book = EN_TO_PT.get(cbook, pt_fallback)
                if len(lemma) < 2 or greek_ratio(lemma) < 0.6:
                    rejected['lemma-not-greek'] += 1
                    continue
                if len(reading) < 2:
                    rejected['empty-reading'] += 1
                    continue
                lemma_word = strip_accents(lemma).lower()
                lemma_word = re.sub(r'[^α-ω]', '', lemma_word)
                if text_words and len(lemma_word) >= 3 and lemma_word not in text_words and verse not in text_numbers:
                    rejected['lemma-not-in-text'] += 1
                    continue
                reference = f'{pt_book} {caddress}'
                key = (reference, lemma, reading[:80])
                if key in seen:
                    continue
                seen.add(key)
                index.setdefault(reference, []).append(len(notes))
                notes.append([
                    reference, 0, '', lemma,
                    [['Brooke-McLean', reading[:300], '']],
                    False,
                ])

    bundle = {
        'notes': notes,
        'index': index,
        'variants': {},
        'witnesses': {},
        'metadata': {
            'edition': 'Brooke-McLean · The Old Testament in Greek (Kingdoms/Chronicles)',
            'source': 'archive.org p1oldtestamentin02broouoft + p3oldtestamentin02broouoft (djvu OCR)',
            'method': 'tools/extract_apparatus_brooke.py (strict gates; see script)',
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
