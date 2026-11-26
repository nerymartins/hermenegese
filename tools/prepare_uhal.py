"""Package the official UHAL ZIP as a separate CC BY-SA 4.0 data asset."""
import gzip
import json
import re
import sys
from pathlib import Path
from zipfile import ZipFile


def display_text(markdown):
    """Keep readable sections and link labels, dropping empty template fields."""
    text = re.sub(r"<!--.*?-->", "", markdown, flags=re.S)
    text = re.sub(r"\[([^\]\n]+)\]\([^\n)]*\)", r"\1", text)
    sections = []
    headings = []
    for raw in text.splitlines():
        line = raw.strip()
        if not line:
            continue
        heading = re.match(r"^(#+)\s+(.*)", line)
        if heading:
            level = len(heading[1])
            headings = [(n, label) for n, label in headings if n < level]
            headings.append((level, heading[2]))
            continue
        if re.fullmatch(r"\* [^:]+:", line):
            continue
        for level, label in headings:
            if label:
                sections.append(label)
        headings = [(level, "") for level, _ in headings]
        sections.append(line.removeprefix("* ") if line.startswith("* ") else line)
    return "\n\n".join(sections)


def main(archive):
    with ZipFile(archive) as source:
        entries = {}
        for path in source.namelist():
            match = re.fullmatch(r"[^/]+/content/H(\d+)\.md", path)
            if not match:
                continue
            markdown = source.read(path).decode("utf-8-sig")
            gloss = re.search(
                r"^#### Glosses:\s*\n\s*([^#\n][^\n]*)",
                markdown,
                re.MULTILINE,
            )
            entries[str(int(match[1]))] = [
                gloss[1].strip().strip(";") if gloss else "",
                display_text(markdown),
            ]
        if not entries:
            raise ValueError("The ZIP contains no UHAL entries")
        license_file = next(name for name in source.namelist() if name.endswith("/LICENSE"))
        output = Path(__file__).resolve().parents[1] / "assets" / "corpora"
        (output / "uhal.LICENSE").write_bytes(source.read(license_file))
        data = json.dumps(entries, ensure_ascii=False, separators=(",", ":"))
        (output / "uhal.json.gz").write_bytes(gzip.compress(data.encode(), mtime=0))
        print(f"{len(entries)} UHAL entries")


if __name__ == "__main__":
    main(sys.argv[1])
