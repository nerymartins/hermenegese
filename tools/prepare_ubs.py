"""Package Portuguese UBS JSON for offline lookups in hermenegese."""
import gzip
import json
import re
import sys
from pathlib import Path

from apply_ubs_stems import add_stems
from prepare_corpora import BOOKS

ROOT = Path(__file__).resolve().parents[1]
DIRECTORY = Path(sys.argv[1])
BOOK_CODES = """GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST
JOB PSA PRO ECC SOL ISA JER LAM EZE DAN HOS JOE AMO OBA JON MIC NAH HAB ZEP HAG ZEC MAL
MAT MAR LUK JOH ACT ROM 1CO 2CO GAL EPH PHI COL 1TH 2TH 1TI 2TI TIT PHM HEB JAM
1PE 2PE 1JO 2JO 3JO JUD REV""".split()


def read(pattern):
    file, = DIRECTORY.glob(pattern)
    return json.loads(file.read_text(encoding="utf-8-sig"))


def reference(value):
    if not isinstance(value, str) or not re.fullmatch(r"[0-9]{14}", value):
        return None
    book, chapter, verse = (int(value[i:i + 3]) for i in (0, 3, 6))
    if not 1 <= book <= len(BOOK_CODES) or chapter == 0 or verse == 0:
        return None
    return f"{BOOKS[BOOK_CODES[book - 1]]} {chapter}:{verse}"


def localizations(values):
    values = values or []
    for language in ("pt", "en"):
        matched = [v for v in values if v.get("LanguageCode") == language
                   and any(v.get(k) for k in ("DefinitionShort", "DefinitionLong",
                                               "Glosses", "Comments", "Label"))]
        if matched:
            return matched
    return []


def domains(pattern):
    result = {}
    for row in read(pattern):
        chosen = localizations(row["SemanticDomainLocalizations"])
        if chosen:
            value = chosen[0]
            result[row["Code"]] = [value.get("Label", ""), *[
                value[key] for key in ("Description", "Comment", "Opposite")
                if value.get(key)
            ]]
    return result


def dictionary(pattern):
    result = []
    for entry in read(pattern):
        senses = []
        for form in entry.get("BaseForms") or []:
            for meaning in form.get("LEXMeanings") or []:
                codes = list(dict.fromkeys(
                    item["DomainCode"]
                    for field in ("LEXDomains", "LEXSubDomains", "LEXCoreDomains")
                    for item in meaning.get(field) or []
                    if item.get("DomainCode")
                ))
                refs = list(dict.fromkeys(
                    citation for item in meaning.get("LEXReferences") or []
                    if (citation := reference(item))
                ))
                for sense in localizations(meaning.get("LEXSenses")):
                    senses.append([
                        sense.get("Glosses") or [],
                        sense.get("DefinitionShort") or sense.get("DefinitionLong") or "",
                        sense.get("Comments") or "",
                        codes, refs,
                    ])
        if senses and entry.get("Lemma"):
            result.append([entry["Lemma"], entry.get("StrongCodes") or [], senses])
    return result


asset = {
    "hebrew": add_stems(dictionary("UBSHebrewDic-*-pt.JSON")),
    "greek": dictionary("UBSGreekNTDic-*-pt.JSON"),
    "hebrewDomains": domains("UBSHebrewDicLexicalDomains-*-pt.JSON"),
    "hebrewContexts": domains("UBSHebrewDicContextualDomains-*-pt.JSON"),
    "greekDomains": domains("UBSGreekNTDicLexicalDomains-*-pt.JSON"),
}
payload = json.dumps(asset, ensure_ascii=False, separators=(",", ":"))
(ROOT / "assets/corpora/ubs_pt.json.gz").write_bytes(
    gzip.compress(payload.encode("utf-8"), mtime=0),
)
print({key: len(value) for key, value in asset.items()})
