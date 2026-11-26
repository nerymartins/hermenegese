"""Extract the historical work from the Full Text Archive HTML transcription."""
import sys
from html.parser import HTMLParser
from pathlib import Path


class BookText(HTMLParser):
    def __init__(self):
        super().__init__()
        self.depth = 0
        self.paragraphs = []
        self.current = None

    def handle_starttag(self, tag, attributes):
        if tag == "div":
            if self.depth or "entry-content" in dict(attributes).get("class", "").split():
                self.depth += 1
        if not self.depth:
            return
        if tag in {"p", "li", "h2", "h3", "pre"}:
            self.current = []
        elif tag == "br" and self.current is not None:
            self.current.append("\n")

    def handle_data(self, data):
        if self.current is not None:
            self.current.append(data)

    def handle_endtag(self, tag):
        if self.depth and tag == "div":
            self.depth -= 1
        if tag in {"p", "li", "h2", "h3", "pre"} and self.current is not None:
            paragraph = "".join(self.current).strip()
            if paragraph:
                self.paragraphs.append(paragraph)
            self.current = None


if __name__ == "__main__":
    parser = BookText()
    parser.feed(Path(sys.argv[1]).read_text(encoding="utf-8"))
    if "LESSON I." not in parser.paragraphs or len(parser.paragraphs) < 100:
        raise ValueError("Unexpected grammar source")
    destination = Path(__file__).resolve().parents[1] / "assets/reference/greek-grammar.txt"
    destination.write_text("\n\n".join(["Greek in a Nutshell", *parser.paragraphs]), encoding="utf-8")
