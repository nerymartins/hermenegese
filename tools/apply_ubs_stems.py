"""Append the Hebrew verbal stem (binyan) to each UBS sense.

Many Hebrew roots change meaning across stems (e.g. למד *learn* in Qal
but *teach* in Piel), and some verbs exist only in a specific stem.
Each UBS sense carries example references; when the occurrences of the
lemma in those verses use, unambiguously, a single stem in at least two
verses and that stem accounts for at least 75% of the unambiguous
occurrences, the sense is labelled with the stem name ('' otherwise).
Labels match lib/hebrew_parsing.dart (_hebrewStems/_aramaicStems).

Run directly to regenerate assets/corpora/ubs_pt.json.gz in place
(idempotent), or let tools/prepare_ubs.py call add_stems() so fresh
regenerations keep the field as sense[5].
"""

import gzip
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSET = ROOT / "assets" / "corpora" / "ubs_pt.json.gz"
MORPHOLOGY = ROOT / "assets" / "corpora" / "hebrew_morphology.json.gz"

HEBREW_STEMS = {
    'q': 'Qal', 'N': 'Nifal', 'p': 'Piel', 'P': 'Pual', 'h': 'Hifil',
    'H': 'Hofal', 't': 'Hitpael', 'o': 'Polel', 'O': 'Polal',
    'r': 'Hitpolel', 'm': 'Poel', 'M': 'Poal', 'k': 'Palel',
    'K': 'Pulal', 'Q': 'Qal passivo', 'l': 'Pilpel', 'L': 'Polpal',
    'f': 'Hitpalpel', 'D': 'Nitpael', 'j': 'Pealal', 'i': 'Pilel',
    'u': 'Hotpaal', 'c': 'Tifil', 'v': 'Hishtafel', 'w': 'Nitpalel',
    'y': 'Nitpoel', 'z': 'Hitpoel',
}
ARAMAIC_STEMS = {
    'q': 'Peal', 'Q': 'Peil', 'u': 'Hitpeel', 'p': 'Pael',
    'P': 'Itpaal', 'M': 'Hitpaal', 'a': 'Afél', 'h': 'Hafél',
    's': 'Safél', 'e': 'Shafél', 'H': 'Hofal', 'i': 'Itpeel',
    't': 'Hishtafel', 'v': 'Ishtafel', 'w': 'Hitafel', 'o': 'Polel',
    'z': 'Itpoel', 'r': 'Hitpolel', 'f': 'Hitpalpel', 'b': 'Hefal',
    'c': 'Tifel', 'm': 'Poel', 'l': 'Palpel', 'L': 'Itpalpel',
    'O': 'Itpolel', 'G': 'Ittafal',
}


def stem_letter(code):
    code = str(code)
    if len(code) < 2:
        return None
    for part in code[1:].split('/'):
        if part.startswith('V') and len(part) > 1:
            return part[1]
    return None


def stem_index(morphology):
    index = defaultdict(set)
    for verse, words in morphology.items():
        for word in words:
            letter = stem_letter(word[2])
            if letter:
                index[(verse, str(word[1]))].add(letter)
    return index


def majority_stem(index, numbers, references):
    votes = Counter()
    for reference in references:
        for number in numbers:
            letters = index.get((reference, number))
            if letters and len(letters) == 1:
                votes[next(iter(letters))] += 1
    if not votes:
        return None
    top, count = votes.most_common(1)[0]
    total = sum(votes.values())
    return top if total >= 2 and count / total >= 0.75 else None


def add_stems(rows, index=None):
    """Append sense[5] (stem label or '') to every sense of each row."""
    if index is None:
        morphology = json.loads(
            gzip.open(MORPHOLOGY, 'rt', encoding='utf-8').read())
        index = stem_index(morphology)
    for row in rows:
        codes = row[1]
        numbers = []
        for code in codes:
            match = re.search(r'\d+', code)
            if match:
                numbers.append(str(int(match.group(0))))
        labels = (HEBREW_STEMS if any(c.startswith('H') for c in codes)
                  else ARAMAIC_STEMS)
        for sense in row[2]:
            letter = majority_stem(index, numbers, sense[4])
            label = labels.get(letter, '') if letter else ''
            if len(sense) > 5:
                sense[5] = label
            else:
                sense.append(label)
    return rows


def main():
    asset = json.loads(gzip.open(ASSET, 'rt', encoding='utf-8').read())
    add_stems(asset['hebrew'])
    payload = json.dumps(asset, ensure_ascii=False, separators=(',', ':'))
    ASSET.write_bytes(gzip.compress(payload.encode('utf-8'), mtime=0))
    labelled = sum(
        1 for row in asset['hebrew'] for sense in row[2] if sense[5])
    print(f'sense[5] rotulados: {labelled}')


if __name__ == '__main__':
    main()
