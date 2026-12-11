#!/usr/bin/env python3
"""Check, or write, what each watch is rated for: monkey.jungle's mapping and docs/devices.md's table.

    python3 tools/rated-jungle.py            (make check-rated)
    python3 tools/rated-jungle.py --write    (make rated)

tools/rated-temperatures.json has, for every product in manifest.xml, the highest temperature its
owner's manual states under Specifications, and the manual. The app shows it before the watch is
first worn in a sauna (design/design.md §18). Only a figure read in Garmin's own manual goes in, never one
inferred from another model; where two manuals of one watch differ, the lower. The charging range is
another thing. Pure Python, no SDK.
"""
import json
import re
import sys

LOWEST = 45     # resources/rated
FOLDERS = {50: 'resources-rated-50', 60: 'resources-rated-60'}
BLOCK = ('# BEGIN generated rated temperature mapping -- tools/rated-jungle.py',
         '# END generated rated temperature mapping')
TABLE = ('<!-- rated: start -->', '<!-- rated: end -->')


def between(text, marks, body, path):
    if marks[0] not in text or marks[1] not in text:
        sys.exit(f'{path} has no "{marks[0]}" and "{marks[1]}"')
    head, rest = text.split(marks[0], 1)
    return f'{head}{marks[0]}\n{body}\n{marks[1]}{rest.split(marks[1], 1)[1]}'


def main(write):
    rated = json.load(open('tools/rated-temperatures.json', encoding='utf-8'))
    products = re.findall(r'<iq:product id="([^"]+)"', open('manifest.xml', encoding='utf-8').read())
    problems = [f'{p} has no rated temperature in tools/rated-temperatures.json' for p in products if p not in rated]
    problems += [f'tools/rated-temperatures.json has {p}, which is not in manifest.xml' for p in rated if p not in products]
    problems += [f'{p}: {r["maxC"]} °C has no resource folder' for p, r in rated.items()
                 if r['maxC'] != LOWEST and r['maxC'] not in FOLDERS]
    for folder, most in {'resources': LOWEST, **{f: m for m, f in FOLDERS.items()}}.items():
        said = re.findall(r'<string id="RatedMax">([^<]*)</string>', open(f'{folder}/rated/rated.xml', encoding='utf-8').read())
        if said != [str(most)]:
            problems.append(f'{folder}/rated/rated.xml says {said}, not {most}')
    if not problems:
        lines = ['# The products rated above the lowest, 45 °C. Regenerate with: make rated']
        lines += [f'{p}.resourcePath = $({p}.resourcePath);{FOLDERS[rated[p]["maxC"]]}'
                  for p in sorted(rated) if rated[p]['maxC'] in FOLDERS]
        groups = {}
        for p in sorted(rated):
            groups.setdefault((rated[p]['maxC'], rated[p]['manual']), []).append(p)
        rows = ['', '| Rated to | Products | Manual |', '|--:|:--|:--|']
        rows += [f'| {c} °C | {", ".join(f"`{p}`" for p in ps)} | [manual]({m}) |' for (c, m), ps in sorted(groups.items())] + ['']
        for path, marks, body in (('monkey.jungle', BLOCK, '\n'.join(lines)), ('docs/devices.md', TABLE, '\n'.join(rows))):
            text = open(path, encoding='utf-8').read()
            want = between(text, marks, body, path)
            if want != text and write:
                open(path, 'w', encoding='utf-8').write(want)
                print(f'  wrote {path}')
            elif want != text:
                problems.append(f'{path} is out of date: run make rated')
    for p in problems:
        print(f'  FAIL  {p}')
    if not problems:
        print(f'  OK    {len(products)} products, each with the temperature its manual states')
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main('--write' in sys.argv[1:]))
