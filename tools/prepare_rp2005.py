"""Convert the accented, parsed Robinson–Pierpont 2005 text to corpus rows."""
import sys
import unicodedata
from pathlib import Path

from prepare_corpora import BOOKS, write

ALIASES = dict(zip(
    "MT MR LU AC RO GA PHP JAS JUDE RE".split(),
    "MAT MAR LUK ACT ROM GAL PHI JAM JUD REV".split(),
))

rows = {}
with Path(sys.argv[1]).open(encoding="utf-8-sig") as source:
    for line in source:
        if not line.strip():
            continue
        code, address, _, _, form, morphology, strong = line.split()
        chapter, verse = map(int, address.split(":"))
        citation = f"{BOOKS[ALIASES.get(code, code)]} {chapter}:{verse}"
        token = unicodedata.normalize("NFC", form)
        number = strong.split("&")[0]
        words = rows.setdefault(citation, [])
        words.append([token, number if number.isdecimal() else "", morphology])

write("rp2005", [[ref, " ".join(word[0] for word in words), words]
                 for ref, words in rows.items()])
print(f"{len(rows)} versículos")
