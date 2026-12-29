#!/usr/bin/env python3
"""Check what GitHub Pages would publish from docs/ (make check-published, #73).

Pages builds docs/ with Jekyll, which publishes every file that docs/_config.yml does not exclude and
whose name, or a folder's above it, does not start with ".", "_" or "#" or end with "~". Two rules:

  - no published file is a Git LFS pointer in git: Pages serves the pointer, not the file;
  - every local file a published page refers to (src, href, srcset, content, url() in its styles) is
    itself published: in git, and not excluded.

Files are read from git's index, where an LFS file is its pointer whether or not it was fetched; the
page and the configuration as they are in the tree. Python's standard library and git only.

  python3 tools/check-published.py [--root <a tree>]
"""
import argparse
import re
import subprocess
import sys
from fnmatch import fnmatchcase
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urljoin, urlsplit

POINTER = b"version https://git-lfs.github.com/spec/"
# The page names itself in full for the link preview.
SITE = "https://wkusnierczyk.github.io/garmin-sauna-app/"


def excludes(config):
    """The patterns under exclude:, in the one form this reads: theme: and a plain list. Anything else
    could change what is published, so it stops the check rather than passing unread."""
    found, inside = [], False
    for n, line in enumerate(config.read_text(encoding="utf-8").splitlines(), 1):
        line = re.sub(r"(^|\s)#.*", "", line).rstrip()
        item = re.fullmatch(r"\s+- (\"[^\"]+\"|'[^']+'|[^\s\"'*&!\[{]\S*)", line)
        if inside and item:
            found.append(item.group(1).strip("\"'"))
        elif line == "exclude:":
            inside = True
        elif line and not re.fullmatch(r"theme:.*", line):
            sys.exit(f"check-published: {config.name}:{n}: not a line this check can read: {line}")
        elif line:
            inside = False
    return found


def published(files, patterns):
    """Jekyll's EntryFilter: a pattern excludes what it matches, "*" crossing folders, and what starts with it."""
    def out(path):
        parts = path.split("/")
        for i, name in enumerate(parts):
            entry = "/".join(parts[:i + 1])
            if name[0] in "._#" or name.endswith("~"):
                return True
            if any(fnmatchcase(entry, p) or entry.startswith(p) for p in patterns):
                return True
        return False
    return {f for f in files if not out(f)}


class References(HTMLParser):
    def __init__(self):
        super().__init__()
        self.found, self.style = [], False

    def css(self, text):
        self.found += [u for _, u in re.findall(r"url\(\s*([\"']?)(.*?)\1\s*\)", text)]

    def handle_starttag(self, tag, attrs):
        self.style = tag == "style"
        for name, value in attrs:
            if not value:
                continue
            if name in ("src", "href", "poster", "data") or (name == "content" and value.startswith(SITE)):
                self.found.append(value)
            elif name in ("srcset", "imagesrcset"):
                self.found += [part.split()[0] for part in value.split(",") if part.strip()]
            elif name == "style":
                self.css(value)

    def handle_endtag(self, tag):
        self.style = False

    def handle_data(self, data):
        if self.style:
            self.css(data)


def main():
    ap = argparse.ArgumentParser(description="What GitHub Pages would publish from docs/.")
    ap.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    root = ap.parse_args().root

    def git(*args):
        return subprocess.run(["git", "-C", str(root), *args], check=True, capture_output=True).stdout

    files = {f.removeprefix("docs/") for f in git("ls-files", "-z", "docs").decode().split("\0") if f}
    site = published(files, excludes(root / "docs" / "_config.yml"))
    if "index.html" not in site:
        sys.exit("check-published: docs/index.html is not published")
    wrong = []
    for f in sorted(site):
        if git("cat-file", "blob", f":docs/{f}").startswith(POINTER):
            wrong.append(f"docs/{f} is published, and is a Git LFS pointer: exclude it in docs/_config.yml, "
                         "or keep it out of LFS in .gitattributes")
    count = 0
    for page in sorted(f for f in site if f.endswith(".html")):
        refs = References()
        refs.feed((root / "docs" / page).read_text(encoding="utf-8"))
        for ref in dict.fromkeys(refs.found):
            url = urlsplit(urljoin(SITE + page, ref))
            if not url.geturl().startswith(SITE):
                continue            # another site, a data: URL
            target = unquote(url.path.removeprefix(urlsplit(SITE).path)) or "index.html"
            count += 1
            if target not in site:
                why = "excluded from the site" if target in files else "not in git"
                wrong.append(f"docs/{page} refers to {ref}, which is {why}")
    for w in wrong:
        print(f"  {w}")
    if wrong:
        sys.exit(f"check-published: {len(wrong)} wrong")
    print(f"check-published: {len(site)} files published, none a Git LFS pointer; the page's {count} local references are among them.")


if __name__ == "__main__":
    main()
