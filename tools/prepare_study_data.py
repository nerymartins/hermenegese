"""Build study data from OSHB, Strong XML, WEB USFX, Berean TSV and TSK ZIP."""
import csv
import gzip
import json
import re
import struct
import sys
import zlib
import xml.etree.ElementTree as et
from pathlib import Path
from zipfile import ZipFile

from prepare_corpora import BOOKS, OUT, write

OSIS = "{http://www.bibletechnologies.net/2003/OSIS/namespace}"
HEBREW_CODES = dict(zip(
    "Gen Exod Lev Num Deut Josh Judg Ruth 1Sam 2Sam 1Kgs 2Kgs 1Chr 2Chr Ezra Neh Esth Job Ps Prov Eccl Song Isa Jer Lam Ezek Dan Hos Joel Amos Obad Jonah Mic Nah Hab Zeph Hag Zech Mal".split(),
    list(BOOKS)[:39], strict=True,
))
ENGLISH = """Genesis|Exodus|Leviticus|Numbers|Deuteronomy|Joshua|Judges|Ruth|1 Samuel|2 Samuel|1 Kings|2 Kings|1 Chronicles|2 Chronicles|Ezra|Nehemiah|Esther|Job|Psalm|Proverbs|Ecclesiastes|Song of Solomon|Isaiah|Jeremiah|Lamentations|Ezekiel|Daniel|Hosea|Joel|Amos|Obadiah|Jonah|Micah|Nahum|Habakkuk|Zephaniah|Haggai|Zechariah|Malachi|Matthew|Mark|Luke|John|Acts|Romans|1 Corinthians|2 Corinthians|Galatians|Ephesians|Philippians|Colossians|1 Thessalonians|2 Thessalonians|1 Timothy|2 Timothy|Titus|Philemon|Hebrews|James|1 Peter|2 Peter|1 John|2 John|3 John|Jude|Revelation"""
BSB_BOOKS = dict(zip(ENGLISH.split("|"), list(BOOKS)[:66], strict=True))
USFM = {"MRK": "MAR", "JHN": "JOH", "PHP": "PHI", "JAS": "JAM",
        "1JN": "1JO", "2JN": "2JO", "3JN": "3JO", "JDE": "JUD",
        "EZK": "EZE", "JOL": "JOE", "NAM": "NAH", "SNG": "SOL"}
HEBREW = re.compile(r"[א-ת]")
SECTION_MARK = re.compile(r"(?:^|\s)[פס](?=\s|$)")


def bare(text):
    return "".join(HEBREW.findall(text))


def morphology(repository, strongs_file):
    lexicon = {}
    for entry in et.parse(strongs_file).iter(f"{OSIS}div"):
        if entry.get("type") != "entry":
            continue
        word = entry.find(f"{OSIS}w")
        if word is None:
            continue
        definition = entry.find(f"{OSIS}note[@type='explanation']")
        body = "" if definition is None else " ".join("".join(definition.itertext()).split())
        lexicon[entry.attrib["n"]] = [word.get("lemma", ""), body, word.get("xlit", "")]
    write("hebrew_strongs", lexicon)

    with gzip.open(OUT / "hebwlc.json.gz", "rt", encoding="utf-8") as source:
        hebrew = dict(json.load(source))
    output = {}
    for book, code in HEBREW_CODES.items():
        for verse in et.parse(repository / f"wlc/{book}.xml").iter(f"{OSIS}verse"):
            _, chapter, number = verse.attrib["osisID"].split(".")
            ref = f"{BOOKS[code]} {chapter}:{number}"
            if ref not in hebrew:
                continue
            words = []
            # Direct children exclude alternate readings inside notes.
            for element in verse.findall(f"{OSIS}w"):
                form = (element.text or "").replace("/", "")
                if not form:
                    continue
                numbers = re.findall(r"\d+", element.get("lemma", ""))
                words.append([form, numbers[-1] if numbers else "", element.get("morph", "")])
            plain = bare(hebrew[ref])
            if words and bare("".join(word[0] for word in words)) in (
                plain, bare(SECTION_MARK.sub("", hebrew[ref])),
            ):
                output[ref] = words
    write("hebrew_morphology", output)
    addresses = {}
    reference_map = et.parse(repository / "wlc/VerseMap.xml")
    for item in reference_map.iter():
        if item.get("type") != "full":
            continue
        pair = []
        for field in ("wlc", "kjv"):
            elements = item.get(field, "").split(".")
            if len(elements) != 3 or not all(value.isdigit() for value in elements[1:]):
                break
            book, chapter, number = elements
            pair.append(f"{BOOKS[HEBREW_CODES[book]]} {chapter}:{number}")
        if len(pair) == 2:
            addresses[pair[0]] = pair[1]
    write("wlc_versification", addresses)


def usfx_address(value):
    parts = value.split(".")
    if len(parts) != 3:
        return None
    code, chapter, verse = parts
    book = BOOKS.get(USFM.get(code, code))
    if book and chapter.isdigit() and verse.isdigit():
        return f"{book} {chapter}:{verse}"
    return None


def cross_references(usfx_file):
    with ZipFile(usfx_file) as archive:
        scripture = et.fromstring(archive.read("engwebp_usfx.xml"))
    output = {}
    for book in scripture.findall("book"):
        current = None
        for item in book.iter():
            if item.tag == "v":
                current = usfx_address(item.get("bcv", ""))
            elif item.tag == "ve":
                current = None
            elif item.tag == "x" and current:
                for link in item.iter("ref"):
                    target = usfx_address(link.get("tgt", ""))
                    if target and target != current:
                        output.setdefault(current, set()).add(target)
    write("cross_references", {ref: sorted(values) for ref, values in output.items()})


TSK_BOOKS = dict(zip(
    "Ge Ex Le Nu De Jos Jud Ru 1Sa 2Sa 1Ki 2Ki 1Ch 2Ch Ezr Ne Es Job Ps Pr Ec So Isa Jer La Eze Da Ho Joe Am Ob Jon Mic Na Hab Zep Hag Zec Mal Mt Mr Lu Joh Ac Ro 1Co 2Co Ga Eph Php Col 1Th 2Th 1Ti 2Ti Tit Phm Heb Jas 1Pe 2Pe 1Jo 2Jo 3Jo Jude Re".split(),
    list(BOOKS)[:66], strict=True,
))
TSK_TAG = re.compile(rb"<scripRef>(.*?)</scripRef>", re.I | re.S)
TSK_ITEM = re.compile(r"(?:([1-3]?[A-Za-z]+)\.?\s*)?(?:(\d+):)?(\d+)(?:-(\d+))?")
TSK_DIRECTORY = "modules/comments/zcom/tsk/"


def tsk(source, canon):
    output = {}
    all_refs = {f"{BOOKS[book]} {address}" for book, addresses in canon.items() for address in addresses}
    with ZipFile(source) as archive:
        for testament, books in (("ot", list(canon)[:39]), ("nt", list(canon)[39:])):
            prefix = TSK_DIRECTORY + testament
            refs = [None, None]
            for book in books:
                refs.append(None)
                previous_chapter = None
                for address in canon[book]:
                    chapter, _ = address.split(":")
                    if chapter != previous_chapter:
                        refs.append(None)
                        previous_chapter = chapter
                    refs.append(f"{BOOKS[book]} {address}")
            index = list(struct.iter_unpack("<IIH", archive.read(prefix + ".bzv")))
            compressed = archive.read(prefix + ".bzz")
            blocks = [
                zlib.decompress(compressed[start:start + length])
                for start, length, _ in struct.iter_unpack("<III", archive.read(prefix + ".bzs"))
            ]
            if len(index) != len(refs):
                raise ValueError(f"Unexpected TSK index length: {len(index)} != {len(refs)}")
            for ref, (block, start, length) in zip(refs, index, strict=True):
                if ref is None or not length:
                    continue
                name, address = ref.rsplit(" ", 1)
                targets = {}
                for section in TSK_TAG.findall(blocks[block][start:start + length]):
                    book, chapter = name, address.split(":")[0]
                    for item in re.split(r"[;,]", section.decode("latin-1")):
                        match = TSK_ITEM.fullmatch(item.strip())
                        if not match:
                            continue
                        abbreviation, new_chapter, begin, finish = match.groups()
                        if abbreviation:
                            if abbreviation not in TSK_BOOKS:
                                continue
                            book = BOOKS[TSK_BOOKS[abbreviation]]
                        if new_chapter:
                            chapter = new_chapter
                        first = int(begin)
                        last = int(finish or begin)
                        for number in range(first, min(last, first + 75) + 1):
                            target = f"{book} {chapter}:{number}"
                            if target != ref and target in all_refs:
                                targets[target] = None
                if targets:
                    output[ref] = list(targets)
    write("tsk_references", output)
    print("TSK links", sum(map(len, output.values())))


def interlinear(tsv):
    collections = {}
    book = None
    verse = None
    with tsv.open(encoding="utf-8-sig", newline="") as source:
        rows = csv.reader(source, delimiter="\t", quoting=csv.QUOTE_NONE)
        next(rows)
        for row in rows:
            if row[12]:
                english, address = row[12].rsplit(" ", 1)
                code = BSB_BOOKS[english]
                book = collections.setdefault(code, {})
                verse = book.setdefault(address, [])
            form, transliteration, translation = (row[i].strip() for i in (5, 7, 18))
            if verse is not None and form and translation and translation != "-":
                verse.append([form, transliteration, translation])
    destination = OUT.parent / "interlinear"
    destination.mkdir(exist_ok=True)
    for code, verses in collections.items():
        content = json.dumps(verses, ensure_ascii=False, separators=(",", ":")).encode()
        (destination / f"{BOOKS[code]}.json.gz").write_bytes(gzip.compress(content, mtime=0))
    print("interlinear", len(collections), "books")
    return collections


if __name__ == "__main__":
    repository, dictionary, usfx, bsb, treasury = map(Path, sys.argv[1:])
    morphology(repository, dictionary)
    cross_references(usfx)
    tsk(treasury, interlinear(bsb))
