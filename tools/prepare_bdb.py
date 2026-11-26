"""Build the offline BDB index from Open Scriptures HebrewLexicon XML."""
import gzip
import json
import re
import sys
import xml.etree.ElementTree as ET
from collections import defaultdict
from pathlib import Path

NS = "{http://openscriptures.github.com/morphhb/namespace}"


def article(entry):
    def render(node):
        content = [node.text or ""]
        for child in node:
            if child.tag == NS + "sense":
                content.append("\n\n" + child.get("n", "") + " " + render(child))
            elif child.tag != NS + "status":
                content.append(render(child))
            content.append(child.tail or "")
        return "".join(content)

    return [
        text for para in render(entry).split("\n\n")
        if (text := " ".join(para.split()))
    ]


def main(directory):
    def read(name):
        return ET.parse(directory / f"{name}.xml")

    source = {
        entry.attrib["id"]: article(entry)
        for entry in read("BrownDriverBriggs").iter(NS + "entry")
    }
    source = {key: value for key, value in source.items() if value}
    lexical = {}
    direct = defaultdict(dict)
    strong = defaultdict(dict)
    for entry in read("LexicalIndex").iter(NS + "entry"):
        xref = entry.find(NS + "xref")
        if xref is None or xref.get("bdb") not in source:
            continue
        entry_id = xref.attrib["bdb"]
        lexical[entry.attrib["id"]] = entry_id
        number = xref.get("strong", "")
        if number.isdecimal():
            direct[str(int(number))][entry_id] = None
    for entry in read("AugIndex").iter(NS + "w"):
        key = re.fullmatch(r"0*([1-9]\d*)[a-z]*", entry.attrib["aug"])
        if key and entry.text in lexical:
            strong[key[1]][lexical[entry.text]] = None
    for number, ids in direct.items():
        strong[number].update(ids)
    payload = {"articles": source, "strong": {number: list(ids) for number, ids in strong.items()}}
    data = json.dumps(payload, ensure_ascii=False, separators=(",", ":"))
    out = Path(__file__).resolve().parents[1] / "assets" / "corpora" / "bdb.json.gz"
    out.write_bytes(gzip.compress(data.encode(), mtime=0))
    print(f"{len(source)} verbetes BDB, {len(strong)} números de Strong")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
