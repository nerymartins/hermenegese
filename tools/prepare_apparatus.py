"""Convert the Guardian Press JSON data wrappers without executing JavaScript."""
import json
import re
import sys
from pathlib import Path

from prepare_corpora import BOOKS, write
from prepare_study_data import BSB_BOOKS

ADDRESS = re.compile(r"(\d+):(\d+)(?:–(?:(\d+):)?(\d+))?")


def field(wrapper, name):
    marker = re.search(r"[{,]" + re.escape(name) + ":", wrapper)
    if not marker:
        raise ValueError(f"Missing field: {name}")
    return json.JSONDecoder().raw_decode(wrapper[marker.end():])[0]


def payload(path, name):
    source = path.read_text(encoding="utf-8-sig")
    prefix = f"window.{name}="
    if not source.startswith(prefix):
        raise ValueError(f"Unexpected data wrapper: {path}")
    return json.JSONDecoder().raw_decode(source[len(prefix):])[0]


def address_key(book, address):
    match = ADDRESS.fullmatch(address)
    if not match:
        raise ValueError(f"Invalid address: {address}")
    chapter, verse, last_chapter, last_verse = match.groups()
    first = f"{book} {chapter}:{verse}"
    if last_verse is None:
        return [first]
    if last_chapter is None or last_chapter == chapter:
        return [f"{book} {chapter}:{number}" for number in range(int(verse), int(last_verse) + 1)]
    # Link both ends of a range crossing chapter boundaries.
    return [first, f"{book} {last_chapter}:{last_verse}"]


def edition_notes(path):
    wrapper = path.read_text(encoding="utf-8-sig")
    books = [BOOKS[BSB_BOOKS[name]] for name in field(wrapper, "books")]
    editions = field(wrapper, "eds")

    def labels(mask, brackets=0, doubles=0):
        result = []
        for i, name in enumerate(editions):
            bit = 1 << i
            if not mask & bit:
                continue
            name = {"ECMs": "ECM†", "RPmg": "RPᵐᵍ"}.get(name, name)
            result.append(f"[[{name}]]" if doubles & bit else f"[{name}]" if brackets & bit else name)
        return " ".join(result)

    notes = []
    index = {}
    for page, book, address, letter, main, alternatives, brackets, split in field(wrapper, "notes"):
        readings = []
        for mask, text, marked, _, _, *double in alternatives:
            readings.append([labels(mask, marked, double[0] if double else 0), text, ""])
        for kind, mask, *_ in brackets:
            readings.append([labels(mask), "", {1: "Colchetes", 2: "Colchetes duplos", 3: "Sinais angulares"}[kind]])
        for key in address_key(books[book], address):
            index.setdefault(key, []).append(len(notes))
        notes.append([f"{books[book]} {address}", page, letter, main, readings, bool(split)])
    return {"notes": notes, "index": index}


def witness_data(variants_path, metadata_path):
    data = payload(variants_path, "GNT_DATA")
    details = payload(metadata_path, "GNT_MSINFO")
    witnesses = {}
    variants = {}
    for doc in data["manuscripts"]:
        ga = doc["ga"]
        detail = details.get(ga, {})
        witnesses[ga] = [
            doc.get("w") or "", doc["date"], detail.get("n", ""), detail.get("lib", ""),
            detail.get("city", ""), detail.get("sh", ""),
        ]
    for variant in data["variants"]:
        name, address = variant["ref"].rsplit(" ", 1)
        book = BOOKS[BSB_BOOKS[name]]
        note = {
            "citation": book + " " + address,
            "page": variant["page"],
            "summary": variant["what"],
            "readings": [
                {
                    "label": reading["label"],
                    "text": reading["greek"],
                    "status": reading.get("status") or "",
                    "witnesses": [[w["ga"], w.get("k") or ""] for w in reading["wits"]],
                    "notes": [[item["who"], item["note"]] for item in reading["notes"]],
                }
                for reading in variant["readings"]
            ],
        }
        for key in address_key(book, address):
            variants.setdefault(key, []).append(note)
    return {"witnesses": witnesses, "variants": variants}


if __name__ == "__main__":
    notes_path, variant_path, metadata_path = map(Path, sys.argv[1:])
    write("greek_apparatus", {
        **edition_notes(notes_path),
        **witness_data(variant_path, metadata_path),
    })
