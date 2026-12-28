#!/usr/bin/env python3
"""Traduz os comentários (JFB e Matthew Henry) para português brasileiro.

Usa o endpoint gratuito do Google Tradutor (gtx), sem chave de API,
preservando o formato JSON compactado (index/text) do aplicativo.
Os arquivos traduzidos são gravados em assets/reference_pt e
assets/reference_mhenry_pt. O progresso é retomável: arquivos já
traduzidos são pulados.
"""
import argparse
import glob
import gzip
import json
import os
import sys
import time
import urllib.parse
import urllib.request

MAX_CHUNK = 3500
ENDPOINT = "https://translate.googleapis.com/translate_a/single"


def split_chunks(text, limit=MAX_CHUNK):
    """Quebra o texto em blocos <= limit, preferindo parágrafos e frases."""
    if len(text) <= limit:
        return [text]
    parts = []
    rest = text
    while len(rest) > limit:
        window = rest[:limit]
        cut = window.rfind("\n\n")
        if cut < limit // 2:
            cut = window.rfind(". ")
        if cut < limit // 2:
            cut = window.rfind("\n")
        if cut < limit // 2:
            cut = limit
        while cut < len(rest) and not rest[cut].isspace() and cut < limit:
            cut += 1
        parts.append(rest[:cut])
        rest = rest[cut:]
    if rest:
        parts.append(rest)
    return parts


def translate_chunk(text, src="en", dst="pt", retries=5):
    data = urllib.parse.urlencode({
        "client": "gtx",
        "sl": src,
        "tl": dst,
        "dt": "t",
        "q": text,
    }).encode()
    url = ENDPOINT
    for attempt in range(retries + 1):
        try:
            req = urllib.request.Request(
                url,
                data=data,
                headers={"User-Agent": "Mozilla/5.0"},
            )
            with urllib.request.urlopen(req, timeout=60) as resp:
                payload = json.load(resp)
            out = "".join(seg[0] for seg in payload[0] if seg and seg[0])
            return out
        except Exception as exc:  # noqa: BLE001
            if attempt == retries:
                raise
            time.sleep(2 + 3 * attempt)
    return text


def translate_text(text, executor):
    chunks = split_chunks(text)
    futures = [executor.submit(translate_chunk, c) for c in chunks]
    return "".join(f.result() for f in futures)


def translate_chunk_direct(text, src="en", dst="pt", retries=5):
    """Traduz um bloco de texto, sem executor (para uso sequencial)."""
    data = urllib.parse.urlencode({
        "client": "gtx",
        "sl": src,
        "tl": dst,
        "dt": "t",
        "q": text,
    }).encode()
    url = ENDPOINT
    for attempt in range(retries + 1):
        try:
            req = urllib.request.Request(
                url,
                data=data,
                headers={"User-Agent": "Mozilla/5.0"},
            )
            with urllib.request.urlopen(req, timeout=60) as resp:
                payload = json.load(resp)
            out = "".join(seg[0] for seg in payload[0] if seg and seg[0])
            return out
        except Exception as exc:  # noqa: BLE001
            if attempt == retries:
                raise
            time.sleep(2 + 3 * attempt)
    return text


def translate_file(src_path, out_path, executor=None, force=False):
    if not force and os.path.exists(out_path) and os.path.getsize(out_path) > 0:
        # Pula apenas se o conteúdo já é português (difere do inglês).
        try:
            with gzip.open(src_path, "rt", encoding="utf-8") as fh:
                src_texts = json.load(fh).get("text") or []
            with gzip.open(out_path, "rt", encoding="utf-8") as fh:
                out_texts = json.load(fh).get("text") or []
            if src_texts != out_texts:
                return 0
        except Exception:  # noqa: BLE001
            pass
    try:
        with gzip.open(src_path, "rt", encoding="utf-8") as fh:
            data = json.load(fh)
    except Exception as exc:  # noqa: BLE001
        print(f"erro ao ler {src_path}: {exc}", flush=True)
        return 0
    texts = data.get("text")
    if not isinstance(texts, list):
        return 0
    translated = []
    total = len(texts)
    for i, text in enumerate(texts):
        if not isinstance(text, str) or not text.strip():
            translated.append(text if isinstance(text, str) else "")
            continue
        try:
            translated.append(
                "".join(translate_chunk_direct(c) for c in split_chunks(text))
            )
        except Exception as exc:  # noqa: BLE001
            print(f"falha em {src_path} texto {i}: {exc}", flush=True)
            translated.append(text)
        if (i + 1) % 10 == 0:
            print(f"  {os.path.basename(src_path)}: {i+1}/{total}", flush=True)
    out = {"index": data.get("index", {}), "text": translated}
    tmp = out_path + ".tmp"
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with gzip.open(tmp, "wt", encoding="utf-8") as fh:
        json.dump(out, fh, ensure_ascii=False)
    os.replace(tmp, out_path)
    return len(texts)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", default="assets/reference")
    parser.add_argument("--out", default="assets/reference_pt")
    parser.add_argument("--workers", type=int, default=1)
    parser.add_argument("--books", nargs="*", help="apenas estes arquivos")
    parser.add_argument("--force", action="store_true", help="retraduzi mesmo se o arquivo já existir em português")
    args = parser.parse_args()

    files = sorted(glob.glob(os.path.join(args.src, "*.json.gz")))
    if args.books:
        wanted = set(args.books)
        files = [f for f in files if os.path.basename(f) in wanted]
    # Traduzir arquivos sequencialmente com pausa entre cada um para evitar limitação de taxa.
    for path in files:
        name = os.path.basename(path)
        out_path = os.path.join(args.out, name)
        print(f"Traduzindo {name} -> {out_path}", flush=True)
        translate_file(path, out_path, None, force=args.force)
        time.sleep(5)  # pausa entre arquivos para evitar erro 429
    print("Concluído.", flush=True)


if __name__ == "__main__":
    sys.exit(main())
