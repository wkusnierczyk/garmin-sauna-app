#!/usr/bin/env python3
"""Test tools/check-published.py (make test-published, #73) on made-up sites: it must pass one that is
right, and fail one that publishes a Git LFS pointer, or refers to a file that is missing, excluded or
not in git. Python's standard library and git only.
"""
import subprocess
import sys
import tempfile
from pathlib import Path

TOOL = Path(__file__).resolve().parent / "check-published.py"
POINTER = "version https://git-lfs.github.com/spec/v1\noid sha256:" + "0" * 64 + "\nsize 5\n"
CONFIG = 'theme: null\nexclude:\n  - "*.md"\n  - images/pointer.png   # in LFS\n'
PAGE = """<!doctype html><meta property="og:image" content="https://wkusnierczyk.github.io/garmin-sauna-app/images/a.webp">
<style>@font-face { src: url(fonts/a.woff2) } .x { background: url("images/a.webp") }</style>
<img src="images/a.webp" srcset="images/a.webp 1x, images/a@2x.webp 2x"><a href="#x"></a><a href="./"></a>
<a href="https://example.com/none.png"></a><img src="data:image/gif;base64,AA=="><script src="js/a.js"></script>
"""
SITE = {"_config.yml": CONFIG, "index.html": PAGE, "a.md": "text", "sub/b.md": "text", "images/a.webp": "a",
        "images/a@2x.webp": "a", "images/pointer.png": POINTER, "fonts/a.woff2": "a", "js/a.js": "a"}

CASES = [
    # what, the files changed (None: removed), the files left out of git, what it must say (None: it passes)
    ("a site that is right", {}, [], None),
    ("a pointer no longer excluded", {"_config.yml": 'theme: null\nexclude:\n  - "*.md"\n'}, [], "images/pointer.png is published"),
    ("a new pointer", {"images/new.png": POINTER}, [], "images/new.png is published"),
    ("a picture that became a pointer", {"images/a@2x.webp": POINTER}, [], "images/a@2x.webp is published"),
    ("a page that shows an excluded file", {"index.html": PAGE + '<img src="images/pointer.png">'}, [], "excluded from the site"),
    ("a page that links a Markdown file", {"index.html": PAGE + '<a href="sub/b.md">b</a>'}, [], "excluded from the site"),
    ("a script that is missing", {"js/a.js": None}, [], "js/a.js, which is not in git"),
    ("a srcset's file that is missing", {"images/a@2x.webp": None}, [], "images/a@2x.webp, which is not in git"),
    ("a font that is missing", {"fonts/a.woff2": None}, [], "fonts/a.woff2, which is not in git"),
    ("a file not added to git", {}, ["images/a.webp"], "images/a.webp, which is not in git"),
    ("a configuration it cannot read", {"_config.yml": CONFIG + "include:\n  - a.md\n"}, [], "not a line this check can read"),
]


def run():
    failed = 0
    for what, changes, left, says in CASES:
        with tempfile.TemporaryDirectory() as work:
            for name, text in {**SITE, **changes}.items():
                if text is not None:
                    path = Path(work, "docs", name)
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_text(text, encoding="utf-8")
            subprocess.run(["git", "-C", work, "init", "-q"], check=True)
            subprocess.run(["git", "-C", work, "add", "-f", "docs"], check=True)
            for name in left:
                subprocess.run(["git", "-C", work, "rm", "-q", "--cached", f"docs/{name}"], check=True)
            r = subprocess.run([sys.executable, str(TOOL), "--root", work], capture_output=True, text=True)
        said = r.stdout + r.stderr
        ok = r.returncode == 0 if says is None else r.returncode != 0 and says in said
        failed += not ok
        print(f"  {'OK  ' if ok else 'FAIL'} {what}" + ("" if ok else f": {said.strip()}"))
    print("test-check-published: " + ("all passed" if not failed else f"{failed} failed"))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(run())
