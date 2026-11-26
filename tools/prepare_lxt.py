"""Convert an authorized CrossWire LXX SWORD ZIP into a local Scripture Forge module."""
import argparse
import gzip
import json
import re
import struct
import zlib
from functools import lru_cache
from zipfile import ZipFile
import xml.etree.ElementTree as ET
from pathlib import Path

from pysword.modules import SwordModules

# OSIS identifiers whose names differ from the app's existing book aliases.
BOOKS = {
    "1Esd": "1 Esdras", "Tob": "Tobias", "1Macc": "1 Macabeus",
    "2Macc": "2 Macabeus", "3Macc": "3 Macabeus", "4Macc": "4 Macabeus",
    "PrMan": "Oração de Manassés", "Sir": "Eclesiástico",
    "PssSol": "Salmos de Salomão", "EpJer": "Carta de Jeremias",
    "PrAzar": "Oração de Azarias", "Sus": "Susana", "Bel": "Bel e o Dragão",
    "1En": "1 Enoque", "Odes": "Odes",
}


def read_verse(raw):
    root = ET.fromstring(f"<verse>{raw}</verse>")
    variants = [
        item for item in root.findall("seg")
        if item.get("type") == "x-variant"
    ]
    if variants:
        selected = next((item for item in variants if item.get("subType") == "x-1"), variants[0])
        for item in variants:
            if item is not selected:
                root.remove(item)
    for parent in root.iter():
        for child in list(parent):
            if child.tag not in {"note", "title"}:
                continue
            # Keep punctuation or text which follows an excluded note.
            siblings = list(parent)
            position = siblings.index(child)
            if position == 0:
                parent.text = (parent.text or "") + (child.tail or "")
            else:
                previous = siblings[position - 1]
                previous.tail = (previous.tail or "") + (child.tail or "")
            parent.remove(child)
    text = " ".join("".join(root.itertext()).split())
    if not text:
        return None
    words = []
    for word in root.iter("w"):
        form = " ".join("".join(word.itertext()).split())
        if not form:
            continue
        strong = re.search(r"(?:^|\s)strong:G0*([1-9]\d*)\b", word.get("lemma", ""))
        code = word.get("morph", "").removeprefix("packard:")
        words.append([form, strong[1] if strong else "", code])
    return text, words


def recover_wrapped_verses(archive):
    """Recover records whose SWORD 16-bit byte size wrapped around."""
    with ZipFile(archive) as source:
        prefix = "modules/texts/ztext/lxx/ot.bz"
        verse_index = source.read(prefix + "v")
        block_index = source.read(prefix + "s")
        compressed = source.read(prefix + "z")
    result = {}
    records = list(struct.iter_unpack("<IIH", verse_index))
    for i, ((block, start, length), (next_block, end, _)) in enumerate(
        zip(records, records[1:])
    ):
        if block != next_block or end - start <= length or (end - start - length) % 65536:
            continue
        offset, size, _ = struct.unpack_from("<III", block_index, block * 12)
        data = zlib.decompress(compressed[offset:offset + size])
        result[i] = data[start:end].decode("utf-8")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("module", type=Path)
    parser.add_argument("output", type=Path)
    options = parser.parse_args()
    modules = SwordModules(str(options.module))
    if "LXX" not in modules.parse_modules():
        parser.error("o ZIP precisa conter o módulo CrossWire LXX")
    bible = modules.get_bible_from_module("LXX")
    bible._decompressed_text = lru_cache(maxsize=1)(bible._decompressed_text)
    structure = bible.get_structure()
    repaired = recover_wrapped_verses(options.module)
    rows = []
    counts = {}
    for book in structure.get_books()["ot"]:
        name = BOOKS.get(book.osis_name, book.osis_name)
        for chapter, length in enumerate(book.chapter_lengths, 1):
            for verse_number in range(1, length + 1):
                key = f"{name} {chapter}:{verse_number}"
                index = structure.ref_to_indicies(book.osis_name, chapter, verse_number)["ot"][0]
                raw = repaired.get(index)
                if raw is None:
                    raw = bible.get(book.osis_name, chapter, verse_number, clean=False)
                if not raw.strip():
                    continue
                try:
                    verse = read_verse(raw)
                except ET.ParseError as error:
                    raise ValueError(f"{key}: XML inválido: {error}") from error
                if verse is not None:
                    text, words = verse
                    rows.append([key, text, words])
                    counts[name] = counts.get(name, 0) + 1
    if not rows:
        parser.error("o módulo não contém versículos")
    payload = {"format": "scripture-forge-lxt-v1", "rows": rows}
    with gzip.open(options.output, "wt", encoding="utf-8") as output:
        json.dump(payload, output, ensure_ascii=False, separators=(",", ":"))
    print(f"{len(rows)} versículos em {len(counts)} livros")


if __name__ == "__main__":
    main()
