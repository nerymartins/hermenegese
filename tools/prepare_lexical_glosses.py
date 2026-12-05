"""Build the offline Portuguese gloss index with Argos English–Portuguese 1.9."""

import argparse
import gzip
import json
from pathlib import Path

import ctranslate2
import sentencepiece


CORPORA = Path(__file__).resolve().parents[1] / "assets" / "corpora"


def read(name):
    with gzip.open(CORPORA / f"{name}.json.gz", "rt", encoding="utf-8") as source:
        return json.load(source)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model", type=Path, help="Extracted Argos model directory")
    model = parser.parse_args().model
    tokenizer = sentencepiece.SentencePieceProcessor(
        model_file=str(model / "sentencepiece.model")
    )
    translator = ctranslate2.Translator(
        str(model / "model"), device="cpu", inter_threads=2, intra_threads=2
    )
    sources = {
        row[column].strip()
        for name, column in (("strongs", 1), ("hebrew_strongs", 1), ("uhal", 0))
        for row in read(name).values()
        if row[column].strip()
    }
    fragments = {
        source: [
            cleaned
            for part in source.split(";")
            if (cleaned := part.strip(" {}\t"))
        ]
        for source in sorted(sources)
    }
    phrases = sorted({part for parts in fragments.values() for part in parts})
    translated = {}
    for start in range(0, len(phrases), 512):
        batch = phrases[start : start + 512]
        results = translator.translate_batch(
            tokenizer.encode(batch, out_type=str),
            beam_size=4,
            max_batch_size=64,
        )
        outputs = [
            " ".join(tokenizer.decode(result.hypotheses[0]).replace("▁", " ").split())
            for result in results
        ]
        translated.update(zip(batch, outputs, strict=True))
    translated.update({
        "a green plant": "planta verde",
        "freshness": "frescor",
        "fresh green": "verdor",
        "while in its freshness": "ainda verde",
        "green shoots": "brotos verdes",
    })
    index = {
        source: [translated[part] for part in parts]
        for source, parts in fragments.items()
        if parts
    }
    data = json.dumps(index, ensure_ascii=False, separators=(",", ":")).encode()
    (CORPORA / "lexical_glosses_pt.json.gz").write_bytes(gzip.compress(data, mtime=0))


if __name__ == "__main__":
    main()
