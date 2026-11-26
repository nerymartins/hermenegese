"""Usage: python3 tools/prepare_corpora.py DOWNLOAD_DIR BYZTXT_DIR STRONGS_XML."""
import csv
import gzip
import json
import re
import sys
import unicodedata
import xml.etree.ElementTree as et
from pathlib import Path
from zipfile import ZipFile

BOOKS = dict(line.split("|") for line in """GEN|Gênesis
EXO|Êxodo
LEV|Levítico
NUM|Números
DEU|Deuteronômio
JOS|Josué
JDG|Juízes
RUT|Rute
1SA|1 Samuel
2SA|2 Samuel
1KI|1 Reis
2KI|2 Reis
1CH|1 Crônicas
2CH|2 Crônicas
EZR|Esdras
NEH|Neemias
EST|Ester
JOB|Jó
PSA|Salmos
PRO|Provérbios
ECC|Eclesiastes
SOL|Cântico dos Cânticos
ISA|Isaías
JER|Jeremias
LAM|Lamentações
EZE|Ezequiel
DAN|Daniel
HOS|Oseias
JOE|Joel
AMO|Amós
OBA|Obadias
JON|Jonas
MIC|Miqueias
NAH|Naum
HAB|Habacuque
ZEP|Sofonias
HAG|Ageu
ZEC|Zacarias
MAL|Malaquias
MAT|Mateus
MAR|Marcos
LUK|Lucas
JOH|João
ACT|Atos
ROM|Romanos
1CO|1 Coríntios
2CO|2 Coríntios
GAL|Gálatas
EPH|Efésios
PHI|Filipenses
COL|Colossenses
1TH|1 Tessalonicenses
2TH|2 Tessalonicenses
1TI|1 Timóteo
2TI|2 Timóteo
TIT|Tito
PHM|Filemom
HEB|Hebreus
JAM|Tiago
1PE|1 Pedro
2PE|2 Pedro
1JO|1 João
2JO|2 João
3JO|3 João
JUD|Judas
REV|Apocalipse
TOB|Tobias
JDT|Judite
ESG|Ester grego
WIS|Sabedoria
SIR|Eclesiástico
BAR|Baruque
DNG|Daniel grego
1MA|1 Macabeus
2MA|2 Macabeus
3MA|3 Macabeus
4MA|4 Macabeus
1ES|1 Esdras
4ES|4 Esdras
PRM|Oração de Manassés
PSX|Salmos adicionais""".splitlines())

OUT = Path(__file__).resolve().parents[1] / "assets" / "corpora"


def write(name, rows):
    data = json.dumps(rows, ensure_ascii=False, separators=(",", ":")).encode()
    (OUT / f"{name}.json.gz").write_bytes(gzip.compress(data, mtime=0))
    print(name, len(rows))


def vpl(downloads, name):
    with ZipFile(downloads / f"{name}_vpl.zip") as archive:
        lines = archive.read(f"{name}_vpl.txt").decode("utf-8-sig").splitlines()
    rows = []
    for line in filter(str.strip, lines):
        book, ref, body = line.split(" ", 2)
        if body.strip():
            rows.append([f"{BOOKS[book]} {ref}", body])
    write(name, rows)


def folded_greek(value):
    return "".join(
        char for char in unicodedata.normalize("NFD", value.lower().replace("ς", "σ"))
        if char.isalpha()
    )


def greek(repository, strongs_xml):
    lexicon = {}
    for entry in et.parse(strongs_xml).iter("entry"):
        head = entry.find("greek")
        definition = entry.find("strongs_def")
        if head is not None:
            words = ""
            if definition is not None:
                for node in definition.iter("strongsref"):
                    prefix = "H" if node.get("language") == "HEBREW" else "G"
                    node.text = prefix + str(int(node.attrib["strongs"]))
                words = " ".join("".join(definition.itertext()).split())
            lexicon[str(int(entry.attrib["strongs"]))] = [head.attrib["unicode"], words]
    rows = []
    tagged = 0
    for book in BOOKS:
        code = "PHP" if book == "PHI" else book
        plain_path = repository / f"csv-unicode/ccat/no-variants/{code}.csv"
        if not plain_path.exists():
            continue
        tag_path = repository / f"csv-unicode/strongs/with-parsing/{code}.csv"
        with tag_path.open(encoding="utf-8-sig", newline="") as source:
            tags = {(x["chapter"], x["verse"]): x["text"] for x in csv.DictReader(source)}
        with plain_path.open(encoding="utf-8-sig", newline="") as source:
            for item in csv.DictReader(source):
                chapter, verse, text = item["chapter"], item["verse"], item["text"]
                tokens = [
                    group for group in text.split() if folded_greek(group)
                ]
                annotations = re.findall(r"(\S+) (\d+) \{([^{}]+)\}", tags.get((chapter, verse), ""))
                row = [f"{BOOKS[book]} {chapter}:{verse}", text]
                if annotations and [folded_greek(x) for x in tokens] == [
                    folded_greek(form) for form, _, _ in annotations
                ]:
                    row.append([
                        [token.strip(",.;··!?“”‘’()[]"), number, morphology]
                        for token, (_, number, morphology) in zip(tokens, annotations)
                    ])
                    tagged += 1
                rows.append(row)
    write("strongs", lexicon)
    write("rp2018", rows)
    print(f"{tagged} versículos com alinhamento morfológico integral")


def main():
    download_dir, byztxt_dir, strongs_file = map(Path, sys.argv[1:])
    for name in ("porbrbsl", "engwebp", "hebwlc", "grcbyz"):
        vpl(download_dir, name)
    greek(byztxt_dir, strongs_file)


if __name__ == "__main__":
    main()
