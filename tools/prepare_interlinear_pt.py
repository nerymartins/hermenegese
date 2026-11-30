"""Convert the published Bíblia Interlinear BLIVRE chapters to offline assets.

Input directory contains dados/cap/<USFM book>/<chapter>.js from
https://josafams.github.io/biblia-interlinear/. See assets/interlinear/SOURCES.md.
"""
import argparse
import gzip
import json
from pathlib import Path

def prepare(source, target):
    count = 0
    for book in sorted(source.iterdir()):
        if not book.is_dir():
            continue
        verses = {}
        for chapter in sorted(book.glob('*.js')):
            payload = chapter.read_text(encoding='utf-8')
            _, data = payload.split(',', 1)
            data = json.JSONDecoder().raw_decode(data)[0]
            for verse in data['v']:
                text = verse['b']
                words = verse.get('w', [])
                rows = []
                for link in verse.get('a', []):
                    word = words[link[0]]
                    offsets = link[1:]
                    assert len(offsets) % 2 == 0
                    spans = list(zip(offsets[::2], offsets[1::2]))
                    # JavaScript offsets are UTF-16 code units.
                    encoded = text.encode('utf-16-le')
                    assert all(0 <= x < y <= len(encoded) // 2 for x, y in spans)
                    if spans:
                        translation = ' '.join(encoded[x*2:y*2].decode('utf-16-le') for x, y in spans)
                        rows.append([spans[0][0], translation, word[0].replace('/', ''), word[1]])
                rows.sort(key=lambda row: row[0])
                if text:
                    verses[f"{data['chapter']}:{verse['n']}"] = [text, [row[1:] for row in rows]]
        target.mkdir(parents=True, exist_ok=True)
        content = json.dumps(verses, ensure_ascii=False, separators=(',', ':')).encode()
        (target / f'{book.name}.json.gz').write_bytes(gzip.compress(content, mtime=0))
        count += len(verses)
    print(f'{count} referências')

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('target', type=Path)
    args = parser.parse_args()
    prepare(args.source, args.target)
