#!/usr/bin/env python3
"""Extract Matthew Henry's *Commentary on the Whole Bible* (1706-1721,
public domain) from the BibleWorks 10 ``mhenry.chm`` help file into the
per-book JSON format consumed by CommentaryPanel
(``assets/reference_mhenry/<book>.json.gz`` -> {index, text}).

Each chapter HTML file (MHC01001.HTM = Genesis 1, ...) carries verse
anchors ``<A NAME="vsN">`` starting each commentary group; the text
before the first anchor is the chapter introduction, prepended to the
first group's text.  A group covers verses from its anchor to the next
anchor minus one (capped by the canonical chapter length).

Run:  python3 tools/extract_commentary_henry.py <chm-dir> <repo-root>
"""
import gzip
import html as htmlmod
import json
import re
import sys
from pathlib import Path

ABBREV = {
    'Gen': 'Gênesis', 'Exo': 'Êxodo', 'Lev': 'Levítico', 'Num': 'Números',
    'Deu': 'Deuteronômio', 'Jos': 'Josué', 'Jdg': 'Juízes', 'Rut': 'Rute',
    '1Sa': '1 Samuel', '2Sa': '2 Samuel', '1Ki': '1 Reis', '2Ki': '2 Reis',
    '1Ch': '1 Crônicas', '2Ch': '2 Crônicas', 'Ezr': 'Esdras',
    'Neh': 'Neemias', 'Est': 'Ester', 'Job': 'Jó', 'Psa': 'Salmos',
    'Pro': 'Provérbios', 'Ecc': 'Eclesiastes', 'Sol': 'Cântico dos Cânticos',
    'Isa': 'Isaías', 'Jer': 'Jeremias', 'Lam': 'Lamentações',
    'Eze': 'Ezequiel', 'Dan': 'Daniel', 'Hos': 'Oseias', 'Joe': 'Joel',
    'Amo': 'Amós', 'Oba': 'Obadias', 'Jon': 'Jonas', 'Mic': 'Miqueias',
    'Nah': 'Naum', 'Hab': 'Habacuque', 'Zep': 'Sofonias', 'Hag': 'Ageu',
    'Zec': 'Zacarias', 'Mal': 'Malaquias', 'Mat': 'Mateus', 'Mar': 'Marcos',
    'Luk': 'Lucas', 'Joh': 'João', 'Act': 'Atos', 'Rom': 'Romanos',
    '1Co': '1 Coríntios', '2Co': '2 Coríntios', 'Gal': 'Gálatas',
    'Eph': 'Efésios', 'Phi': 'Filipenses', 'Col': 'Colossenses',
    '1Th': '1 Tessalonicenses', '2Th': '2 Tessalonicenses',
    '1Ti': '1 Timóteo', '2Ti': '2 Timóteo', 'Tit': 'Tito', 'Phm': 'Filemom',
    'Heb': 'Hebreus', 'Jam': 'Tiago', '1Pe': '1 Pedro', '2Pe': '2 Pedro',
    '1Jo': '1 João', '2Jo': '2 João', '3Jo': '3 João', 'Jud': 'Judas',
    'Rev': 'Apocalipse',
}

TITLE_RE = re.compile(r'<TITLE>([^<]*)</TITLE>', re.I)
ANCHOR_RE = re.compile(r'<A NAME="vs(\d+)"', re.I)
TAG_RE = re.compile(r'<[^>]+>')


def html_to_paragraphs(fragment):
    fragment = re.sub(r'(?i)</?(?:p|br|div|tr)[^>]*>', '\n\n', fragment)
    text = TAG_RE.sub(' ', fragment)
    text = htmlmod.unescape(text).replace('\xa0', ' ')
    paragraphs = []
    for chunk in text.split('\n\n'):
        chunk = re.sub(r'\s+', ' ', chunk).strip()
        if chunk:
            paragraphs.append(chunk)
    return paragraphs


def main():
    src, repo = Path(sys.argv[1]), Path(sys.argv[2])
    outdir = repo / 'assets' / 'reference_mhenry'
    outdir.mkdir(parents=True, exist_ok=True)

    # Canonical chapter lengths from an existing corpus (porbrbsl list form).
    corpora = json.loads(
        gzip.open(repo / 'assets/corpora/porbrbsl.json.gz', 'rt', encoding='utf-8').read()
    )
    max_verse = {}
    for entry in corpora:
        ref = entry[0] if isinstance(entry, list) else entry.get('reference', '')
        book, _, address = ref.rpartition(' ')
        if ':' in address:
            chapter, verse = address.split(':')
            max_verse[(book, int(chapter))] = max(
                max_verse.get((book, int(chapter)), 0), int(verse)
            )

    per_book = {}
    skipped = 0
    for path in sorted(src.glob('MHC*.HTM')):
        page = path.read_text(encoding='utf-8', errors='ignore')
        title_match = TITLE_RE.search(page[:4000])
        if not title_match:
            skipped += 1
            continue
        title = re.match(r'^(\S+)\s+(\d+)\s*$', title_match.group(1).strip())
        if not title or title.group(1) not in ABBREV:
            skipped += 1
            continue
        book = ABBREV[title.group(1)]
        chapter = int(title.group(2))
        anchors = [(m.start(), int(m.group(1))) for m in ANCHOR_RE.finditer(page)]
        if not anchors:
            skipped += 1
            continue
        book_data = per_book.setdefault(book, {'index': {}, 'text': []})
        limit = max_verse.get((book, chapter), 0)
        intro = page[:anchors[0][0]]
        intro_paragraphs = html_to_paragraphs(intro)
        # Drop the chapter heading lines from the introduction if present.
        intro_paragraphs = [
            p for p in intro_paragraphs
            if not re.fullmatch(r'[A-Z ]*(CHAP\.|CHAPTER)[^A-Za-z]*', p)
            and len(p) > 40
        ]
        # Anchors come in clusters (vs1, vs2, vs3 with the group's text
        # after the last anchor of the cluster).  Accumulate pending
        # verses until a segment with actual paragraphs is found, then
        # assign that text to the whole pending range.
        pending_from = anchors[0][1]
        first = True
        for i, (pos, verse) in enumerate(anchors):
            end = anchors[i + 1][0] if i + 1 < len(anchors) else len(page)
            paragraphs = html_to_paragraphs(page[pos:end])
            if not paragraphs:
                continue
            if first:
                paragraphs = intro_paragraphs + paragraphs
                first = False
            text_index = len(book_data['text'])
            book_data['text'].append('\n\n'.join(paragraphs))
            last = verse
            if i + 1 == len(anchors) and limit:
                last = limit
            for v in range(pending_from, last + 1):
                book_data['index'][f'{chapter}:{v}'] = text_index
            pending_from = verse + 1

    total_notes = 0
    for book, data in sorted(per_book.items()):
        with gzip.open(outdir / f'{book}.json.gz', 'wt', encoding='utf-8') as fh:
            json.dump(data, fh, ensure_ascii=False)
        total_notes += len(data['index'])
        print(f'{book}: {len(data["index"])} verses, {len(data["text"])} groups')
    print(f'total verse entries: {total_notes}, skipped files: {skipped}')


if __name__ == '__main__':
    main()
