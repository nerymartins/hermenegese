#!/usr/bin/env python3
"""Traduz comentários JFB/Henry para pt-BR com Argos Translate (offline).

Usa o modelo en->pt do Argos via CTranslate2 + SentencePiece, sem o
tokenizador Stanza (incompatível com torch>=2.6). Formato index/text
preservado. Retomável: arquivo já traduzido (textos diferentes do
inglês-fonte) é pulado.
"""
import argparse
import glob
import gzip
import json
import os
import re
import sys
import time

import ctranslate2
import sentencepiece as spm

MODEL_BASE = os.path.expanduser(
    "~/.local/share/argos-translate/packages/translate-en_pt-1_9"
)
SENTENCE_RE = re.compile(r"(?<=[.!?;:])\s+(?=[A-Z0-9\"'(<])")


def detokenize(tokens):
    text = ""
    for token in tokens:
        if token.startswith("▁"):
            text += " " + token[1:]
        else:
            text += token
    text = text.strip()
    text = re.sub(r"\s+([,.!?;:%)\]])", r"\1", text)
    text = re.sub(r"([(\[])\s+", r"\1", text)
    text = re.sub(r"\s+([’']\s)", r"\1", text)
    return text


def split_sentences(text):
    parts = []
    for paragraph in text.split("\n\n"):
        if not paragraph.strip():
            parts.append(paragraph)
            continue
        start = 0
        for m in SENTENCE_RE.finditer(paragraph):
            parts.append(paragraph[start:m.start()])
            start = m.end()
        parts.append(paragraph[start:])
    return parts


class ArgosTranslator:
    def __init__(self):
        self.sp = spm.SentencePieceProcessor(
            model_file=os.path.join(MODEL_BASE, "sentencepiece.model")
        )
        self.tr = ctranslate2.Translator(
            os.path.join(MODEL_BASE, "model"), device="cpu", compute_type="int8"
        )

    def translate_texts(self, texts):
        # Achata em frases, traduz em lotes e remonta preservando \n\n.
        flat = []
        spans = []
        for text in texts:
            parts = split_sentences(text)
            spans.append((len(flat), len(flat) + len(parts)))
            flat.extend(parts)
        translated = [""] * len(flat)
        batch, batch_idx = [], []

        def flush():
            if not batch:
                return
            results = self.tr.translate_batch(
                batch, batch_type="examples", max_batch_size=32
            )
            for i, res in zip(batch_idx, results):
                translated[i] = detokenize(res.hypotheses[0])
            batch.clear()
            batch_idx.clear()

        for i, sent in enumerate(flat):
            if not sent.strip():
                translated[i] = sent
                continue
            batch.append(self.sp.encode(sent, out_type=str))
            batch_idx.append(i)
            if len(batch) >= 32:
                flush()
        flush()
        return ["\n\n".join(translated[a:b]) for a, b in spans]


def already_translated(src_path, out_path):
    if not os.path.exists(out_path):
        return False
    try:
        with gzip.open(src_path, "rt", encoding="utf-8") as fh:
            src = json.load(fh).get("text") or []
        with gzip.open(out_path, "rt", encoding="utf-8") as fh:
            out = json.load(fh).get("text") or []
        return src != out
    except Exception:  # noqa: BLE001
        return False


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", default="assets/reference")
    parser.add_argument("--out", default="assets/reference_pt")
    parser.add_argument("--books", nargs="*", help="apenas estes arquivos")
    args = parser.parse_args()

    files = sorted(glob.glob(os.path.join(args.src, "*.json.gz")))
    if args.books:
        wanted = set(args.books)
        files = [f for f in files if os.path.basename(f) in wanted]
    # Só traduz os livros que já têm arquivo em --out (escopo pt atual),
    # salvo se nenhum destino existir ainda (modo Henry).
    translator = ArgosTranslator()
    for path in files:
        name = os.path.basename(path)
        out_path = os.path.join(args.out, name)
        if already_translated(path, out_path):
            print(f"já traduzido: {name}", flush=True)
            continue
        with gzip.open(path, "rt", encoding="utf-8") as fh:
            data = json.load(fh)
        texts = data.get("text") or []
        print(f"traduzindo {name}: {len(texts)} textos", flush=True)
        t0 = time.time()
        translated = []
        chunk = 200
        for i in range(0, len(texts), chunk):
            part = texts[i:i + chunk]
            ready = [t if isinstance(t, str) else "" for t in part]
            translated.extend(translator.translate_texts(ready))
            print(f"  {name}: {min(i + chunk, len(texts))}/{len(texts)}", flush=True)
        out = {"index": data.get("index", {}), "text": translated}
        os.makedirs(args.out, exist_ok=True)
        tmp = out_path + ".tmp"
        with gzip.open(tmp, "wt", encoding="utf-8") as fh:
            json.dump(out, fh, ensure_ascii=False)
        os.replace(tmp, out_path)
        print(f"  {name} em {time.time() - t0:.0f}s", flush=True)
    print("Concluído.", flush=True)


if __name__ == "__main__":
    sys.exit(main())
