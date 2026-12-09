#!/usr/bin/env python3
"""Gera assets/corpora/wiktionary_pt.json.gz a partir das glosas traduzidas.

Uso:
    python tools/prepare_wiktionary_pt.py <traducoes.json> [saida]

Formato da entrada (JSON): {"G2288": [["morte"], ["cadáver"]], ...}
com os sentidos já traduzidos para português (verbos no infinitivo,
substantivos e adjetivos no singular). A saída é o mapa código Strong
grego -> sentidos, compactado com gzip (mtime=0).
"""

import gzip
import io
import json
import pathlib
import re
import sys


def main() -> None:
    source = pathlib.Path(sys.argv[1])
    destino = (
        pathlib.Path(sys.argv[2])
        if len(sys.argv) > 2
        else pathlib.Path("assets/corpora/wiktionary_pt.json.gz")
    )
    data = json.loads(source.read_text(encoding="utf-8"))
    out = {}
    for code, senses in data.items():
        match = re.fullmatch(r"([GHA])0*(\d+)([AB]?)", str(code).strip().upper())
        if not match:
            continue
        cleaned = [
            [str(gloss).strip() for gloss in sense if str(gloss).strip()]
            for sense in senses
        ]
        cleaned = [sense for sense in cleaned if sense]
        if cleaned:
            out[f"{match.group(1)}{int(match.group(2))}{match.group(3).lower()}"] = cleaned
    buffer = io.BytesIO()
    with gzip.GzipFile(
        filename="", mode="wb", compresslevel=9, mtime=0, fileobj=buffer
    ) as handle:
        handle.write(
            json.dumps(out, ensure_ascii=False, separators=(",", ":")).encode()
        )
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_bytes(buffer.getvalue())
    print(f"{len(out)} códigos -> {destino}")


if __name__ == "__main__":
    main()
