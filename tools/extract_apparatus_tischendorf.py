#!/usr/bin/env python3
"""Extract Tischendorf's critical apparatus from the BibleWorks 10
``tisch.chm`` help file (found in /home/hugo/Downloads/BW10, extracted
with unshield + 7z) into the app's bundle format.

Each chapter HTML file has one block per variation unit:

    <span class=scripRefInHdr_in>Mat 1:1</span> ...
    <span class="greek_hdr">Bi,bloj gene,sewj ...</span>   (the lemma)
    ... apparatus discussion with <span class="greek">...</span> words,
    witness sigla links, and '|' separators between variants.

Greek in the CHM uses the BibleWorks Greek transliteration encoding
(lowercase a=alpha ... w=omega, c=chi, x=xi; ',' acute, '.' grave,
'/' and '=' circumflex, '`' rough breathing, 'v' after a vowel smooth
breathing, 'V' before a capital smooth breathing, '~' before a capital
rough breathing, '[' rough+acute, ']' rough, ';' smooth+acute,
'<' dialytika).  ``decode_bwgreek`` converts it to Unicode Greek; the
mapping was validated against the RP2005 text in assets/corpora.

Run:  python3 tools/extract_apparatus_tischendorf.py <chm-dir> <out.json.gz>
"""
import gzip
import html as htmlmod
import json
import re
import sys
import unicodedata
from pathlib import Path

LOWER = {'a': 'α', 'b': 'β', 'c': 'χ', 'd': 'δ', 'e': 'ε', 'f': 'φ', 'g': 'γ',
         'h': 'η', 'i': 'ι', 'j': 'ς', 'k': 'κ', 'l': 'λ', 'm': 'μ', 'n': 'ν',
         'o': 'ο', 'p': 'π', 'q': 'θ', 'r': 'ρ', 's': 'σ', 't': 'τ', 'u': 'υ',
         'w': 'ω', 'x': 'ξ', 'y': 'ψ', 'z': 'ζ'}
UPPER = {'A': 'Α', 'B': 'Β', 'C': 'Χ', 'D': 'Δ', 'E': 'Ε', 'F': 'Φ', 'G': 'Γ',
         'H': 'Η', 'I': 'Ι', 'K': 'Κ', 'L': 'Λ', 'M': 'Μ', 'N': 'Ν', 'O': 'Ο',
         'P': 'Π', 'Q': 'Θ', 'R': 'Ρ', 'S': 'Σ', 'T': 'Τ', 'U': 'Υ', 'W': 'Ω',
         'X': 'Ξ', 'Y': 'Ψ', 'Z': 'Ζ'}
VOWELS = set('αεηιουωΑΕΗΙΟΥΩ')
MARKS = {',': '\u0301', '.': '\u0300', '/': '\u0342', '=': '\u0342',
         '`': '\u0314', '[': '\u0314\u0301', ']': '\u0314',
         ';': '\u0313\u0301', '<': '\u0308'}


def decode_bwgreek(s):
    out, pending, i = [], None, 0
    while i < len(s):
        ch = s[i]
        if ch == 'V' and i + 1 < len(s) and s[i + 1] in 'AEHIOUY':
            pending = '\u0313'; i += 1; continue
        if ch == '~' and i + 1 < len(s) and s[i + 1] in 'AEHIOUY':
            pending = '\u0314'; i += 1; continue
        if ch == 'v' and ((out and out[-1][-1] in VOWELS) or i == 0):
            if out and out[-1][-1] in VOWELS:
                out[-1] += '\u0313'
            else:
                pending = '\u0313'
            i += 1; continue
        if ch == '-' and out and out[-1][-1] in VOWELS:
            out[-1] += '\u0313'; i += 1; continue
        if ch == '*' and out and '\u0308' in out[-1]:
            out[-1] += '\u0301'; i += 1; continue
        if ch in LOWER:
            out.append(LOWER[ch])
            if pending:
                out[-1] += pending; pending = None
        elif ch in UPPER:
            out.append(UPPER[ch])
            if pending:
                out[-1] += pending; pending = None
        elif ch in MARKS:
            if out:
                out[-1] += MARKS[ch]
        elif ch == "'":
            if out and out[-1][-1] in VOWELS:
                out[-1] += '\u0313'
            else:
                out.append('’')
        elif ch == '(':
            out.append(',')
        elif ch == ')':
            out.append('.')
        elif ch == 'V':
            out.append('’')
        elif ch == 'v':
            out.append('ϛ')
        else:
            out.append(ch)
        i += 1
    return unicodedata.normalize('NFC', ''.join(out))


BOOKS = [  # (CHM directory, Portuguese canonical name) in canonical order
    ('Mat', 'Mateus'), ('Mar', 'Marcos'), ('Luk', 'Lucas'), ('Joh', 'João'),
    ('Act', 'Atos'), ('Rom', 'Romanos'), ('1Co', '1 Coríntios'),
    ('2Co', '2 Coríntios'), ('Gal', 'Gálatas'), ('Eph', 'Efésios'),
    ('Phi', 'Filipenses'), ('Col', 'Colossenses'),
    ('1Th', '1 Tessalonicenses'), ('2Th', '2 Tessalonicenses'),
    ('1Ti', '1 Timóteo'), ('2Ti', '2 Timóteo'), ('Tit', 'Tito'),
    ('Phm', 'Filemom'), ('Heb', 'Hebreus'), ('Jam', 'Tiago'),
    ('1Pe', '1 Pedro'), ('2Pe', '2 Pedro'), ('1Jo', '1 João'),
    ('2Jo', '2 João'), ('3Jo', '3 João'), ('Jud', 'Judas'),
    ('Rev', 'Apocalipse'),
]

VERSE_RE = re.compile(
    r'class=scripRefInHdr_in>([^<]+)</span>'
    r'(.*?)'
    r'(?=class=scripRefInHdr_in>|$)',
    re.S,
)
GREEK_SPAN_RE = re.compile(r'<span class="greek[^"]*"[^>]*>(.*?)</span>', re.S)
GREEK_HDR_RE = re.compile(r'<span class="greek_hdr">(.*?)</span>', re.S)
TAG_RE = re.compile(r'<[^>]+>')


def clean_body(fragment):
    def repl(match):
        inner = htmlmod.unescape(TAG_RE.sub('', match.group(1)))
        return decode_bwgreek(inner)

    text = GREEK_SPAN_RE.sub(repl, fragment)
    text = TAG_RE.sub(' ', text)
    text = htmlmod.unescape(text)
    return re.sub(r'\s+', ' ', text).strip()


def main():
    src, out = Path(sys.argv[1]), Path(sys.argv[2])
    notes, index = [], {}
    seen = set()
    skipped = 0

    for book_dir, book_pt in BOOKS:
        for chapter_file in sorted((src / book_dir).glob('ch*.html')):
            page = chapter_file.read_text(encoding='utf-8', errors='ignore')
            for match in VERSE_RE.finditer(page):
                label = match.group(1).strip()
                fragment = match.group(2)
                address = label[len(book_dir):].strip()
                if not re.fullmatch(r'\d+:\d+', address):
                    skipped += 1
                    continue
                reference = f'{book_pt} {address}'
                hdr = GREEK_HDR_RE.search(fragment)
                lemma_raw = htmlmod.unescape(
                    TAG_RE.sub('', hdr.group(1)) if hdr else ''
                ).strip()
                lemma = decode_bwgreek(lemma_raw)
                body = clean_body(fragment)
                segments = [s.strip() for s in body.split('|')]
                segments = [s for s in segments if len(s) >= 2]
                if not segments:
                    skipped += 1
                    continue
                lemma = lemma.split('|')[0].strip()
                greek_words = re.findall(r'[\u0370-\u03ff\u1f00-\u1fff][\u0370-\u03ff\u1f00-\u1fff\u0300-\u036f]*', lemma)
                if len(greek_words) < 2:
                    words = re.findall(r'[\u0370-\u03ff\u1f00-\u1fff][\u0370-\u03ff\u1f00-\u1fff\u0300-\u036f]*', segments[0])
                    lemma = ' '.join(words[:6]) or (greek_words[0] if greek_words else '—')
                key = (reference, lemma, segments[0][:80])
                if key in seen:
                    continue
                seen.add(key)
                index.setdefault(reference, []).append(len(notes))
                notes.append([
                    reference, 0, '', lemma,
                    [['Tischendorf', segment[:300], ''] for segment in segments[:10]],
                    False,
                ])

    bundle = {
        'notes': notes,
        'index': index,
        'variants': {},
        'witnesses': {},
        'metadata': {
            'edition': 'Tischendorf · Novum Testamentum Graece (8ª ed., aparato)',
            'source': 'BibleWorks 10 REF-Tisch/tisch.chm (BW10/BibleWorks10rev2.iso)',
            'method': 'tools/extract_apparatus_tischendorf.py',
            'notes': len(notes),
            'verses': len(index),
            'skipped': skipped,
        },
    }
    with gzip.open(out, 'wt', encoding='utf-8') as fh:
        json.dump(bundle, fh, ensure_ascii=False)
    print(f'wrote {out}: {len(notes)} notes, {len(index)} verses, skipped={skipped}')


if __name__ == '__main__':
    main()
