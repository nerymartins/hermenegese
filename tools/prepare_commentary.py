"""Export the CrossWire JFB zCom4 module using the KJV verse addresses."""
import gzip
import json
import re
import struct
import sys
import zlib
from html.parser import HTMLParser
from pathlib import Path
from zipfile import ZipFile

from prepare_corpora import BOOKS, OUT


class OsisText(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.parts = []

    def handle_starttag(self, tag, attrs):
        fields = dict(attrs)
        if tag in {"title", "p", "lb", "br"} or (
            tag == "div" and fields.get("type") in {"x-p", "x-q"}
        ):
            self.parts.append("\n")

    def handle_endtag(self, tag):
        if tag in {"p", "title"}:
            self.parts.append("\n")

    def handle_data(self, data):
        self.parts.append(data)

    def paragraphs(self):
        return [text for line in "".join(self.parts).splitlines()
                if (text := re.sub(r"\s+", " ", line).strip())]


def book_keys(books):
    yield None
    yield None
    for name in books:
        yield None
        previous_chapter = None
        with gzip.open(OUT.parent / "interlinear" / f"{name}.json.gz", "rt", encoding="utf-8") as source:
            for address in json.load(source):
                chapter, _ = address.split(":")
                if chapter != previous_chapter:
                    yield None
                    previous_chapter = chapter
                yield name, address


def main():
    source = Path(sys.argv[1])
    directory = OUT.parent / "reference"
    directory.mkdir(exist_ok=True)
    books = list(BOOKS.values())[:66]
    saved = {}
    with ZipFile(source) as archive:
        for testament, section in (("ot", books[:39]), ("nt", books[39:])):
            prefix = f"modules/comments/zcom/jfb/{testament}"
            indexes = struct.iter_unpack("<III", archive.read(prefix + ".bzv"))
            compressed = archive.read(prefix + ".bzz")
            blocks = [zlib.decompress(compressed[start:start + size])
                      for start, size, _ in struct.iter_unpack("<III", archive.read(prefix + ".bzs"))]
            for key, (book, start, size) in zip(book_keys(section), indexes, strict=True):
                if key is None or not size:
                    continue
                parser = OsisText()
                parser.feed(blocks[book][start:start + size].decode("utf-8"))
                parser.close()
                paragraphs = parser.paragraphs()
                if paragraphs:
                    name, address = key
                    data = saved.setdefault(name, {"index": {}, "text": []})
                    index = data["index"]
                    text = data["text"]
                    content = "\n\n".join(paragraphs)
                    if text and text[-1] == content:
                        index[address] = len(text) - 1
                    else:
                        index[address] = len(text)
                        text.append(content)
    for name, data in saved.items():
        (directory / f"{name}.json.gz").write_bytes(
            gzip.compress(json.dumps(data, ensure_ascii=False, separators=(",", ":")).encode(), mtime=0)
        )
    print(len(saved), "books", sum(len(book["index"]) for book in saved.values()), "addresses")


if __name__ == "__main__":
    main()
