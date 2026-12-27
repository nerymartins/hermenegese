#!/usr/bin/env python3
"""Extract De Rossi, *Variae Lectiones Veteris Testamenti* (1784-1788),
from the archive.org Google-OCR text (identifier ``VariaeLectiones``,
volumes 1-4) into the app's bundle format.

Structure of the OCR text: running heads give the current book in
capitals (GENESIS, EXODUS, ...); each entry is headed by roman chapter
and verse (``XIV 17 ...``), with the Hebrew lemma (badly OCRed) followed
by a Latin gloss and discussion citing manuscripts (``cod. Kenn.``,
``cod. mei``, ``Sam.``, ``Vulg.`` ...).  ``Ibid.`` continues the
previous verse.

Faithfulness gates -- an entry is kept only when ALL hold:
  * a specific book running head was seen recently (<= 200 lines);
  * chapter/verse exist for that book in
    ``assets/corpora/lxx_versification.json.gz`` (canonical ranges);
  * the joined entry text is at least 40 chars and contains a
    manuscript-discussion marker.
Hebrew-range characters are dropped from the displayed lemma (the OCR
of pointed Hebrew is unreliable); the Latin text is kept verbatim.

Run:  python3 tools/extract_apparatus_derossi.py <vol1.txt> <vol2.txt>
     <vol3.txt> <vol4.txt> <out.json.gz>
"""
import gzip
import json
import re
import sys
import unicodedata
from collections import Counter
from pathlib import Path

# Latin running head -> (Portuguese canonical, lxx_versification prefix)
BOOKS = {
    'GENESIS': ('Gênesis', 'genesis'),
    'EXODUS': ('Êxodo', 'exodus'),
    'LEVITICUS': ('Levítico', 'leviticus'),
    'NUMERI': ('Números', 'numbers'),
    'DEUTERONOMIUM': ('Deuteronômio', 'deuteronomy'),
    'JOSUE': ('Josué', 'joshua'),
    'JUDICES': ('Juízes', 'judges'),
    'RUTH': ('Rute', 'ruth'),
    'I SAMUEL': ('1 Samuel', '1 samuel'),
    'II SAMUEL': ('2 Samuel', '2 samuel'),
    'I REGUM': ('1 Reis', '1 kings'),
    'II REGUM': ('2 Reis', '2 kings'),
    'ISAIAS': ('Isaías', 'isaiah'),
    'JEREMIAS': ('Jeremias', 'jeremiah'),
    'EZECHIEL': ('Ezequiel', 'ezekiel'),
    'DANIEL': ('Daniel', 'daniel'),
    'HOSEA': ('Oseias', 'hosea'),
    'JOEL': ('Joel', 'joel'),
    'AMOS': ('Amós', 'amos'),
    'ABDIAS': ('Obadias', 'obadiah'),
    'JONAS': ('Jonas', 'jonah'),
    'MICHAEAS': ('Miqueias', 'micah'),
    'NAHUM': ('Naum', 'nahum'),
    'HABACUC': ('Habacuque', 'habakkuk'),
    'SOPHONIAS': ('Sofonias', 'zephaniah'),
    'AGGAEUS': ('Ageu', 'haggai'),
    'ZACHARIAS': ('Zacarias', 'zechariah'),
    'MALACHIAS': ('Malaquias', 'malachi'),
    'PSALMI': ('Salmos', 'psalms'),
    'JOB': ('Jó', 'job'),
    'PROVERBIA': ('Provérbios', 'proverbs'),
    'ECCLESIASTES': ('Eclesiastes', 'ecclesiastes'),
    'CANTICUM CANTICORUM': ('Cântico dos Cânticos', 'song of solomon'),
}

ROMAN = {'I': 1, 'V': 5, 'X': 10, 'L': 50, 'C': 100, 'D': 500, 'M': 1000}
MARKERS = ('cod.', 'Kenn', 'Sam.', 'Vulg', 'Lxx', 'Targ', 'mei', 'Syrus',
           'Arabs', 'Chaldaeus', 'Theod.', 'Symm.', 'Aquila')
ENTRY_RE = re.compile(r'^\s*([IVXLCDM]{1,6})\s+(\d{1,3})\s+\S')
IBID_RE = re.compile(r'^\s*Ibid\.')


def parse_roman(token):
    token = token.upper()
    if not token or any(c not in ROMAN for c in token):
        return None
    total, prev = 0, 0
    for ch in reversed(token):
        value = ROMAN[ch]
        total = total - value if value < prev else total + value
        prev = max(prev, value)
    return total if 1 <= total <= 151 else None


def strip_accents(text):
    return ''.join(
        c for c in unicodedata.normalize('NFD', text)
        if unicodedata.category(c) != 'Mn'
    ).upper()


def clean(text):
    # Drop Hebrew-range characters (unreliable OCR) and soft hyphens.
    text = ''.join(c for c in text if not ('\u0590' <= c <= '\u05ff'))
    text = text.replace('\xad', '').replace('¬', '')
    return re.sub(r'\s+', ' ', text).strip()


def main():
    *sources, out = [Path(p) for p in sys.argv[1:]]
    repo = Path(__file__).resolve().parent.parent
    versification = json.loads(
        gzip.open(repo / 'assets/corpora/lxx_versification.json.gz', 'rt', encoding='utf-8').read()
    )
    chapter_limit = {}
    for key in versification:
        book, address = key.rsplit(' ', 1)
        chapter, verse = address.split(':')
        ref = (book, int(chapter))
        chapter_limit[ref] = max(chapter_limit.get(ref, 0), int(verse))

    notes, index = [], {}
    seen = set()
    rejected = Counter()

    for src in sources:
        lines = src.read_text(encoding='utf-8', errors='ignore').split('\n')
        book_pt = prefix = None
        book_line = -10**9
        pending = None  # (reference, [lines]) being accumulated

        def flush():
            nonlocal pending
            if pending is None:
                return
            reference, (pt, pfx, ch, vs), body_lines = pending
            pending = None
            text = clean(' '.join(body_lines))
            text = re.sub(r'^[IVXLCDM]+\s+\d+\s+', '', text)
            limit = chapter_limit.get((pfx, ch), 0)
            if not (1 <= vs <= limit):
                rejected['verse-out-of-range'] += 1
                return
            if len(text) < 40:
                rejected['too-short'] += 1
                return
            if not any(m in text for m in MARKERS):
                rejected['no-marker'] += 1
                return
            key = (reference, text[:100])
            if key in seen:
                return
            seen.add(key)
            latin_head = text[:70]
            lemma = latin_head if latin_head else reference
            index.setdefault(reference, []).append(len(notes))
            notes.append([
                reference, 0, '', lemma,
                [['De Rossi', text[:300], '']],
                False,
            ])

        for number, line in enumerate(lines):
            plain = strip_accents(line).strip()
            plain = re.sub(r'[^A-Z ]', '', plain).strip()
            if plain in BOOKS and len(line.strip()) <= 30:
                flush()
                book_pt, prefix = BOOKS[plain]
                book_line = number
                continue
            head = ENTRY_RE.match(line)
            ibid = IBID_RE.match(line)
            if head and book_pt and number - book_line <= 200:
                flush()
                chapter = parse_roman(head.group(1))
                verse = int(head.group(2))
                if chapter is None:
                    rejected['bad-roman'] += 1
                    continue
                pending = (
                    f'{book_pt} {chapter}:{verse}',
                    (book_pt, prefix, chapter, verse),
                    [line.strip()],
                )
                continue
            if ibid and pending is not None:
                pending[2].append(line.strip())
                continue
            if pending is not None:
                if re.fullmatch(r'\s*\d{1,4}\s*', line):  # page number
                    continue
                pending[2].append(line.strip())
        flush()

    bundle = {
        'notes': notes,
        'index': index,
        'variants': {},
        'witnesses': {},
        'metadata': {
            'edition': 'De Rossi · Variae Lectiones Veteris Testamenti (1784–1788)',
            'source': 'archive.org VariaeLectiones (Google OCR, djvu.txt vols. 1–4)',
            'method': 'tools/extract_apparatus_derossi.py (strict gates; see script)',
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
