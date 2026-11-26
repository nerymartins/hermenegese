"""Convert the OpenBible.info merged TSV and Natural Earth land GeoJSON."""
import json
import re
import sys
from pathlib import Path

from prepare_corpora import BOOKS, write

BOOK_LABELS = """Gen|Ex|Lev|Num|Deut|Josh|Judg|Ruth|1 Sam|2 Sam|1 Kgs|2 Kgs|1 Chr|2 Chr|Ezra|Neh|Est|Job|Ps|Prov|Eccl|Sng|Isa|Jer|Lam|Ezek|Dan|Hos|Joel|Amos|Obad|Jonah|Mic|Nahum|Hab|Zeph|Hag|Zech|Mal|Matt|Mark|Luke|John|Acts|Rom|1 Cor|2 Cor|Gal|Eph|Phil|Col|1 Thes|2 Thes|1 Tim|2 Tim|Titus|Phlm|Heb|Jas|1 Pet|2 Pet|1 John|2 John|3 John|Jude|Rev"""
REFERENCES = dict(zip(BOOK_LABELS.split("|"), list(BOOKS.values())[:66], strict=True))
ALIASES = {
    "Jerusalem": "Jerusalém", "Bethlehem": "Belém", "Nazareth": "Nazaré",
    "Damascus": "Damasco", "Rome": "Roma", "Athens": "Atenas",
    "Alexandria": "Alexandria", "Babylon": "Babilônia", "Jericho": "Jericó",
    "Corinth": "Corinto", "Ephesus": "Éfeso", "Capernaum": "Cafarnaum",
    "Sodom": "Sodoma", "Egypt": "Egito", "Mount Sinai": "Monte Sinai",
    "Nineveh": "Nínive", "Tarsus": "Tarso", "Cyprus": "Chipre",
}


def places(source):
    for line in source.read_text(encoding="utf-8-sig").splitlines():
        fields = line.split("\t")
        if line.startswith("#") or len(fields) < 5:
            continue
        name, root, lat, lon, citations, *_ = fields
        try:
            point = [float(coordinate.strip("~<>?")) for coordinate in (lat, lon)]
        except ValueError:
            point = []
        if point and not (-90 <= point[0] <= 90 and -180 <= point[1] <= 180):
            point = []
        references = {}
        for citation in re.split(r",\s*", citations):
            if " " not in citation:
                continue
            book, address = citation.strip().rsplit(" ", 1)
            if book in REFERENCES and re.fullmatch(r"\d+:\d+", address):
                references[f"{REFERENCES[book]} {address}"] = None
        yield [
            ALIASES.get(name, name), name, root, point,
            any(marker in lat + lon for marker in "~<>?"), list(references),
        ]


def geography(source):
    data = json.loads(source.read_text(encoding="utf-8"))
    for feature in data["features"]:
        geometry = feature["geometry"]
        polygons = [geometry["coordinates"]] if geometry["type"] == "Polygon" else geometry["coordinates"]
        for polygon in polygons:
            yield [[[round(x, 4), round(y, 4)] for x, y in ring] for ring in polygon]


if __name__ == "__main__":
    gazetteer, land = map(Path, sys.argv[1:])
    write("atlas", {"places": list(places(gazetteer)), "land": list(geography(land))})
