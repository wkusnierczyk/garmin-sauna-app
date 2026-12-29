#!/usr/bin/env python3
"""The product page's watch, generated from the watch simulator, so that the two cannot drift.

  python3 tools/page-watch.py             write docs/js/sauna-watch.js
  python3 tools/page-watch.py --check     fail if docs/js/sauna-watch.js is not what it would write

Reads design/simulations/watch.html and writes one script, which holds the simulator's script whole,
its bench markup and its stylesheet (scoped under .sim). Every change it makes to the simulator's text
is a checked substitution: each must match exactly once, or the tool fails and writes nothing. The
script defines window.SaunaWatch(env), the simulator's closure as a factory whose document, window,
localStorage, performance and requestAnimationFrame are the caller's (env), and
SaunaWatch.mount(host, options), which fills a <form> with the bench and runs one simulator in it.
The page (docs/index.html) runs two: a hidden one on its own clock for the hero, and one to try
(docs/development.md, The product page). Standard library only. --source and --out are for
tools/test-page-watch.py.
"""
import argparse
import json
import re
import sys
from pathlib import Path


def once(text, old, new, what):
    n = text.count(old)
    if n != 1:
        sys.exit(f"page-watch: {what}: expected one match, found {n}")
    return text.replace(old, new)


def between(text, start, end, what):
    i = text.find(start)
    j = text.find(end, i + len(start)) if i >= 0 else -1
    if i < 0 or j < 0 or text.count(start) != 1:
        sys.exit(f"page-watch: {what}: not found once")
    return text[i + len(start):j]


# The simulator's colour and font tokens, renamed --sim-* so that they never meet the page's.
SIM_TOKENS = ["bg", "panel", "ink", "muted", "line", "accent-ink", "accent", "heat", "cold", "rest",
              "bezel-a", "bezel-b", "btn-hi", "btn", "press", "font-ui", "font-mono"]


def scope_css(css):
    """Prefix every rule of the simulator's stylesheet with .sim, rename its tokens, and drop its
    :root token blocks (the page maps the --sim-* tokens to its own)."""
    css = re.sub(r"/\*.*?\*/", "", css, flags=re.S)
    for t in SIM_TOKENS:
        css = re.sub(r"--" + re.escape(t) + r"(?![\w-])", "--sim-" + t, css)

    def blocks(s):
        out, i = [], 0
        while True:
            j = s.find("{", i)
            if j < 0:
                break
            depth, k = 1, j + 1
            while depth:
                if s[k] == "{":
                    depth += 1
                elif s[k] == "}":
                    depth -= 1
                k += 1
            out.append((s[i:j].strip(), s[j + 1:k - 1]))
            i = k
        return out

    def walk(s):
        res = []
        for prelude, body in blocks(s):
            if prelude.startswith("@keyframes"):
                res.append(f"{prelude} {{{body}}}")
            elif prelude.startswith("@media"):
                inner = walk(body)
                if inner:
                    res.append(f"{prelude} {{\n{inner}\n}}")
            elif ":root" in prelude:
                continue          # the simulator's palette: the page sets the tokens
            else:
                sels = []
                for sel in prelude.split(","):
                    sel = sel.strip()
                    sels.append(".sim" if sel == "body" else ".sim " + sel)
                res.append(f"{', '.join(sels)} {{{body.strip()}}}")
        return "\n".join(res)

    return walk(css)


ROOT = Path(__file__).resolve().parent.parent


def main():
    ap = argparse.ArgumentParser(description="The product page's watch, from the watch simulator.")
    ap.add_argument("--check", action="store_true", help="compare, do not write")
    ap.add_argument("--source", type=Path, default=ROOT / "design/simulations/watch.html")
    ap.add_argument("--out", type=Path, default=ROOT / "docs/js/sauna-watch.js")
    args = ap.parse_args()
    html = args.source.read_text(encoding="utf-8")

    script = between(html, "<script>\n(() => {\n'use strict';\n", "\n})();\n</script>", "the script")
    # The one change to the model's text: Barlow's numbers are Ubuntu Mono in the simulator, its
    # stand-in for the watch's Inconsolata (design.md 5.7); the page bundles Inconsolata itself.
    script = once(script, """mono: '"Ubuntu Mono", "JetBrains Mono", ui-monospace, Menlo, monospace'""",
                  """mono: '"Inconsolata", ui-monospace, Menlo, monospace'""", "Barlow's numbers")
    # The free edition by the page's name for it, in the edition card's line about it.
    script = once(script, "    : 'Sauna, free. Four settings,", "    : 'Sauna Lite, free. Four settings,", "Lite's line")
    store = re.search(r"const STORE = '([^']+)';", script)
    if not store:
        sys.exit("page-watch: the settings key")

    bench = between(html, '<div class="page">', "\n</div>\n\n<script>", "the bench")
    bench = '<div class="page">' + bench + "\n</div>"
    # The editions by their store names, as the page calls them.
    bench = once(bench, '<label for="ed-lite">Lite, free</label>', '<label for="ed-lite">Sauna Lite, free</label>', "Lite's label")
    bench = once(bench, '<label for="ed-premium">Premium</label>', '<label for="ed-premium">Sauna Premium</label>', "Premium's label")
    # The rail's cards sit under the page's own h2: one level down.
    bench = re.sub(r"<h2( id=\"h-[a-z]+\">[^<]*)</h2>", r"<h3\1</h3>", bench)
    if "<h2" in bench.split("</header>", 1)[1]:
        sys.exit("page-watch: a card heading left at h2")

    styles = re.findall(r"<style>(.*?)</style>", html, flags=re.S)
    if len(styles) != 3:
        sys.exit("page-watch: expected three style blocks")
    css = scope_css(styles[2]).replace(".sim .card h2", ".sim .card h3")

    api = ("S, cfg, frame, draw, go, press, physDown, physUp, releaseAll, releaseKeys, startSession, finishSession, "
           "tickSession, advance, fastForward, settingsChanged, LIBRARY, listedPrograms, curStep, "
           "KIND_COLOR, BTN_ANGLE, placeLabels, placeLegend")
    js = f"""// GENERATED from design/simulations/watch.html: do not edit; change the simulator and regenerate.
// The watch simulator's script, whole, as a factory: window.SaunaWatch(env) runs it with the
// caller's document, window, localStorage, performance and requestAnimationFrame, so that a page can
// run it in a part of itself, hidden or shown, on its own clock. Its changes to the text: Barlow's
// numbers in Inconsolata, the watch's own, where the simulator stands in Ubuntu Mono, and the free
// edition called Sauna Lite, as the page calls it. tools/page-watch.py writes it, make check-page checks it.
// SaunaWatch.mount(host, options) fills a <form> (its own radio groups) with the simulator's bench,
// its ids prefixed, and its stylesheet, scoped under .sim and its tokens renamed --sim-*.
"use strict";
window.SaunaWatch = function (env) {{
  const {{ document, window, localStorage, performance, requestAnimationFrame }} = env;
{script}
  return {{ {api} }};
}};
SaunaWatch.STORE = {json.dumps(store.group(1))};
SaunaWatch.BENCH = {json.dumps(bench)};
SaunaWatch.CSS = {json.dumps(css)};
SaunaWatch.mount = function (host, o) {{
  if (!document.getElementById("sauna-watch-css")) {{
    const st = document.createElement("style");
    st.id = "sauna-watch-css"; st.textContent = SaunaWatch.CSS;
    document.head.prepend(st);
  }}
  const p = o.prefix;
  host.classList.add("sim");
  host.innerHTML = SaunaWatch.BENCH;
  for (const el of host.querySelectorAll("[id]")) el.id = p + el.id;
  for (const el of host.querySelectorAll("label[for]")) el.htmlFor = p + el.htmlFor;
  for (const el of host.querySelectorAll("[aria-labelledby]"))
    el.setAttribute("aria-labelledby", el.getAttribute("aria-labelledby").split(" ").map(i => p + i).join(" "));
  host.addEventListener("submit", e => e.preventDefault());
  const device = host.querySelector("#" + p + "device");
  const sel = s => s.replace(/#([A-Za-z][\\w-]*)/g, (_, id) => "#" + p + id);
  const keys = new Set(["keydown", "keyup"]);
  const store = {{ [SaunaWatch.STORE]: JSON.stringify(o.seed || {{}}) }};
  const env = {{
    document: {{
      getElementById: id => host.querySelector("#" + p + id),
      querySelector: s => host.querySelector(sel(s)),
      querySelectorAll: s => host.querySelectorAll(sel(s)),
      createElement: t => document.createElement(t),
      addEventListener: (t, f, c) => (t === "visibilitychange" ? document : host).addEventListener(t, f, c),
      get hidden() {{ return document.hidden; }},
      get fonts() {{ return document.fonts; }},
    }},
    // Keys reach the watch only from inside it (its bench, or its device wherever the page puts it),
    // never from the rest of the page; the window's resize and blur stay the window's.
    window: {{
      matchMedia: q => window.matchMedia(q),
      addEventListener: (t, f, c) => (keys.has(t) ? [host, device] : [window]).forEach(el => el.addEventListener(t, f, c)),
    }},
    localStorage: {{ getItem: k => (k in store ? store[k] : null), setItem: (k, v) => {{ store[k] = String(v); }} }},
    performance: o.clock ? {{ now: o.clock }} : window.performance,
    requestAnimationFrame: o.raf || (cb => window.requestAnimationFrame(cb)),
  }};
  const api = window.SaunaWatch(env);
  // Focus that leaves the simulator takes the keys' releases with it: the keys held are let go.
  const inside = el => !!el && (host.contains(el) || device.contains(el));
  for (const el of [host, device]) el.addEventListener("focusout", e => {{ if (!inside(e.relatedTarget)) api.releaseKeys(); }});
  api.host = host; api.device = device;
  api.watch = host.querySelector("#" + p + "watch");
  api.canvas = host.querySelector("#" + p + "cv");
  return api;
}};
"""
    try:
        rel = args.out.resolve().relative_to(ROOT)
    except ValueError:
        rel = args.out
    if args.check:
        if not args.out.exists() or args.out.read_text(encoding="utf-8") != js:
            sys.exit(f"page-watch: {rel} is not the simulator's: run python3 tools/page-watch.py")
        print(f"page-watch: {rel} is the simulator's.")
        return
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(js, encoding="utf-8")
    print(f"page-watch: wrote {rel}, {len(js)} bytes")


if __name__ == "__main__":
    main()
