"""Extract reference-only data from Open Scriptorium's verse_pairs.jsonl."""
import argparse
import gzip
import json
import re
from pathlib import Path

# Rahlfs references used by the CrossWire LXX module. It stores the Ezra
# and Nehemiah sections of Esdras B under their separate book names.
VARIANTS = {
    "psalms-lxx": "psalms",
    "jeremiah-lxx": "jeremiah",
    "job-lxx": "job",
    "joshua-vaticanus-b": "joshua",
    "judges-vaticanus-b": "judges",
    "daniel-theodotion": "daniel",
    "esther-greek": "esther",
}
SKIP = {"joshua", "judges", "daniel"}
REFERENCE = re.compile(r"\d+:\d+")


def title(slug):
    return slug.replace("-", " ")


def pairs(lines):
    output = {}
    for line in lines:
        row = json.loads(line)
        book, ref = row["grk_book"], row["grk_ref"]
        if book in SKIP or not REFERENCE.fullmatch(ref):
            continue
        if book == "2-esdras":
            chapter, verse = map(int, ref.split(":"))
            book = "ezra" if chapter <= 10 else "nehemiah"
            ref = f"{chapter if chapter <= 10 else chapter - 10}:{verse}"
        source = f"{title(VARIANTS.get(book, book))} {ref}"
        equivalents = [
            f"{title(row['mt_book'])} {target}"
            for target in row.get("mt_refs", [])
            if REFERENCE.fullmatch(target)
        ]
        if source in output:
            raise ValueError(f"Referência LXX repetida: {source}")
        output[source] = equivalents
    return output


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("target", type=Path)
    args = parser.parse_args()
    with args.source.open(encoding="utf-8") as source:
        output = pairs(source)
    payload = json.dumps(output, separators=(",", ":")).encode()
    args.target.write_bytes(gzip.compress(payload, mtime=0))
    print(f"{len(output)} referências LXX")
