#!/usr/bin/env python3
"""The built-in programs: check them, and turn them into what the watch loads.

    python3 tools/make-programs.py            (make programs: write the files below)
    python3 tools/make-programs.py --check    (make check-programs: exit 1 if one is out of date)

programs/*.json are the source, in the program model's schema (design/design.md §9.1) and in the
order the watch lists them; the companion is to ship the same files. Every program is held to the
validator's rules (§11): one that blocks fails, and so does one that only warns, since what ships
with the app should need no note. Lite has the first five, Premium all of them (§8, §20.2). From
them this writes:

  resources/programs/<slug>.json   the compact form (§9.2) of Lite's five: id, rev, name, and the
                                   steps as [kind, dur, round, label, detail, tempC]
  resources/programs/programs.xml  their resource ids, loaded one at a time when one is opened
  premium/resources-base/programs/ the same for the others, which only Premium has
  source/BuiltIns.mc               what the list shows without loading any of them: Lite's five in
                                   (:lite) declarations, all of them in (:premium) ones
  design/simulations/watch.html    the same programs, in its BUILTINS block, so that the simulator
                                   lists what each edition lists (the first five, or all ten)

It also checks that every program has its on-or-off setting in Premium (§8), the first five on
(premium/resources-base/settings/settings.xml).

The validator's numbers are the design's placeholders, not safe limits. Pure Python, no SDK.
"""
import glob
import json
import os
import re
import sys

CHECK = '--check' in sys.argv[1:]
KINDS = ('heat', 'cold', 'rest')
SAUNAS = {'finnish': 'Finnish', 'finnishLoyly': 'löyly', 'steam': 'steam', 'infrared': 'infrared'}
WATERS = ('plunge', 'shower')
MAX_ON_WATCH = 8
# The programs on at first in Premium, and the only ones Lite has.
ON_AT_FIRST = 5
LITE = 'resources/programs'
PREMIUM = 'premium/resources-base/programs'
SETTINGS = 'premium/resources-base/settings/settings.xml'
PROPERTIES = 'premium/resources-base/properties/properties.xml'
# Lite builds from a tree without premium/ (make check-lite): there, only Lite's files are made or checked.
WITH_PREMIUM = os.path.isdir('premium')

problems = []


def validate(program):
    """The rules of design/design.md §11: (level, message) for each one broken."""
    out = []
    steps = program.get('steps', [])
    if not any(s['kind'] == 'heat' for s in steps):
        return [('block', 'no heat step')]
    for n, (s, before) in enumerate(zip(steps, [None] + steps), 1):
        where, minutes = f"step {n} ({s['label']})", s['dur'] / 60
        if s['kind'] == 'heat':
            temp = s.get('sauna', {}).get('tempC', 0)
            if minutes < 1 or minutes > 30:
                out.append(('block', f'{where} is {minutes:g} min of heat'))
            elif minutes > 20:
                out.append(('warn', f'{where} is over 20 min of heat'))
            if temp > 110:
                out.append(('block', f'{where} is over 110 °C'))
            elif temp > 100:
                out.append(('warn', f'{where} is over 100 °C'))
            if before and before['kind'] == 'heat':
                out.append(('warn', f'{where} follows heat with no rest or cold between'))
        if s['kind'] == 'cold':
            temp = s.get('water', {}).get('tempC', 99)
            if minutes > 10:
                out.append(('block', f'{where} is over 10 min of cold'))
            elif minutes > 5:
                out.append(('warn', f'{where} is over 5 min of cold'))
            if temp < 0:
                out.append(('block', f'{where} is under 0 °C'))
            elif temp < 4:
                out.append(('warn', f'{where} is under 4 °C'))
    rounds, hours = max(s['round'] for s in steps), sum(s['dur'] for s in steps) / 3600
    if rounds > 10:
        out.append(('block', f'{rounds} rounds'))
    elif rounds > 6:
        out.append(('warn', f'{rounds} rounds'))
    if hours > 3:
        out.append(('block', f'{hours:.1f} h in all'))
    elif hours > 2:
        out.append(('warn', f'{hours:.1f} h in all'))
    return out


def shape(program, path):
    """What the schema asks for, as far as the watch relies on it."""
    out = []
    if program.get('schema') != 1 or program.get('origin') != 'builtin' or not isinstance(program.get('rev'), int):
        out.append('schema must be 1, origin builtin, and rev a number')
    if not re.fullmatch(r'b_[a-z]+(_[a-z]+)*', program.get('id', '')):
        out.append('id must read b_<words>')
    elif not path.endswith('-' + program['id'][2:].replace('_', '-') + '.json'):
        out.append('the file must be named after the id')
    last = 1
    for n, s in enumerate(program['steps'], 1):
        ok = s['kind'] in KINDS and isinstance(s['dur'], int) and s['dur'] > 0 and s['label']
        if s['kind'] == 'heat':
            ok = ok and s.get('sauna', {}).get('type') in SAUNAS
        if s['kind'] == 'cold':
            ok = ok and s.get('water', {}).get('type') in WATERS
        ok = ok and s['round'] in (last, last + 1)
        last = s['round']
        if not ok:
            out.append(f'step {n} is malformed')
    return out


def detail(s):
    if s['kind'] == 'heat':
        return f"{s['sauna']['tempC']}°C · {SAUNAS[s['sauna']['type']]}"
    if s['kind'] == 'cold':
        return f"{s['water']['tempC']}°C water"
    return 'Transition' if s['dur'] <= 60 else 'Room air'


def temp(s):
    return s.get('sauna', s.get('water', {})).get('tempC')


def compact(program):
    rows = ',\n'.join('  ' + json.dumps([s['kind'], s['dur'], s['round'], s['label'], detail(s), temp(s)],
                                        ensure_ascii=False) for s in program['steps'])
    head = ', '.join(f'"{k}": {json.dumps(program[k], ensure_ascii=False)}' for k in ('id', 'rev', 'name'))
    return f'{{{head}, "steps": [\n{rows}\n]}}\n'


def camel(program):
    return ''.join(w.capitalize() for w in program['id'][2:].split('_'))


def monkey(programs):
    def rows(values):
        return ',\n'.join(f'        {v}' for v in values)

    def edition(name, few):
        return f'''    ({name})
    const COUNT = {len(few)};

    ({name})
    const NAMES = [
{rows(json.dumps(p['name'], ensure_ascii=False) for p in few)}
    ] as Array<String>;

    // Each one's rounds, and its length in seconds.
    ({name})
    const ROUNDS = [{', '.join(str(max(s['round'] for s in p['steps'])) for p in few)}] as Array<Number>;
    ({name})
    const TOTALS = [{', '.join(str(sum(s['dur'] for s in p['steps'])) for p in few)}] as Array<Number>;

    ({name})
    function resource(index as Number) as ResourceId {{
        return ([
{rows(f'    Rez.JsonData.Program{camel(p)}' for p in few)}
        ] as Array<ResourceId>)[index];
    }}
'''
    return f'''import Toybox.Lang;


// GENERATED by tools/make-programs.py (make programs) from programs/*.json. Do not edit.
//
// What the program list shows of the built-in programs (design/design.md §10.1), so that it loads
// none of them: a program's steps are a resource, loaded when it is opened (Program.load). Lite has
// the first {ON_AT_FIRST}, and Premium all {len(programs)} (§20.2), so each edition has its own declarations.
module BuiltIns {{

    // How many may be on the watch at once (design/design.md §10.5).
    const MOST = {MAX_ON_WATCH};

    // ---- Lite's

{edition(':lite', programs[:ON_AT_FIRST])}
    // ---- Premium's

{edition(':premium', programs)}
    // Each one's setting: whether it is listed on the watch (design/design.md §8).
    (:premium)
    const PROPERTIES = [
{rows(f'"show{camel(p)}"' for p in programs)}
    ] as Array<String>;

}}
'''


PAGE = 'design/simulations/watch.html'
PAGE_BLOCK = re.compile(r'(// BEGIN built-in programs[^\n]*\n).*?(\n// END built-in programs)', re.S)


def page(programs):
    """The simulator with its BUILTINS block made from the programs, or None without the block."""
    text = open(PAGE, encoding='utf-8').read()
    if not PAGE_BLOCK.search(text):
        return None
    rows = ',\n'.join(
        f'  {{ name: {json.dumps(p["name"], ensure_ascii=False)}, steps: [\n'
        + ',\n'.join('    ' + json.dumps([s['kind'], s['dur'], s['round'], s['label'], detail(s), temp(s)],
                                          ensure_ascii=False) for s in p['steps'])
        + '\n  ] }' for p in programs)
    block = f'const BUILTINS = [\n{rows},\n];'
    return PAGE_BLOCK.sub(lambda m: m.group(1) + block + m.group(2), text, count=1)


def resources(programs, whose):
    rows = '\n'.join(f'    <jsonData id="Program{camel(p)}" filename="{p["id"][2:]}.json"/>' for p in programs)
    return ('<resources>\n    <!-- GENERATED by tools/make-programs.py (make programs) from programs/*.json. '
            f'Do not edit. {whose} -->\n{rows}\n</resources>\n')


paths = sorted(glob.glob('programs/*.json'))
programs = []
for path in paths:
    with open(path, encoding='utf-8') as f:
        program = json.load(f)
    found = shape(program, path) or [f'{level}: {message}' for level, message in validate(program)]
    problems += [f'{path}: {m}' for m in found]
    programs.append(program)
if len({p['id'] for p in programs}) != len(programs) or not programs:
    problems.append('programs/ must hold programs, each with an id of its own')

if not problems:
    lite, more = programs[:ON_AT_FIRST], programs[ON_AT_FIRST:]
    wanted = {'source/BuiltIns.mc': monkey(programs),
              f'{LITE}/programs.xml': resources(lite, 'The programs Lite has, and Premium too.')}
    wanted.update({f'{LITE}/{p["id"][2:]}.json': compact(p) for p in lite})
    if WITH_PREMIUM:
        wanted[f'{PREMIUM}/programs.xml'] = resources(more, 'The programs only Premium has.')
        wanted.update({f'{PREMIUM}/{p["id"][2:]}.json': compact(p) for p in more})
        os.makedirs(PREMIUM, exist_ok=True)
    simulator = page(programs)
    if simulator is None:
        problems.append(f'{PAGE} must have its "// BEGIN built-in programs" ... "// END built-in programs" block')
    else:
        wanted[PAGE] = simulator
    for path in sorted(glob.glob(f'{LITE}/*') + glob.glob(f'{PREMIUM}/*')):
        if path not in wanted:
            if CHECK:
                problems.append(f'{path} belongs to no program: run make programs')
            else:
                os.remove(path)
    for path, text in wanted.items():
        have = open(path, encoding='utf-8').read() if os.path.exists(path) else None
        if have == text:
            continue
        if CHECK:
            problems.append(f'{path} is out of date: run make programs')
        else:
            with open(path, 'w', encoding='utf-8') as f:
                f.write(text)
            print(f'  wrote {path}')
            if path == PAGE:
                print(f'  NOTE  republish the watch simulator published for the owner from {PAGE}'
                      " (the link in design/design.md's header)")
    table = open(PROPERTIES, encoding='utf-8').read() if WITH_PREMIUM else ''
    screen = open(SETTINGS, encoding='utf-8').read() if WITH_PREMIUM else ''
    for n, p in enumerate(programs if WITH_PREMIUM else []):
        key, on = f'show{camel(p)}', 'true' if n < ON_AT_FIRST else 'false'
        if not re.search(rf'<property id="{key}" type="boolean">{on}</property>', table):
            problems.append(f'{PROPERTIES} must declare {key}, {on} at first')
        if f'"@Properties.{key}"' not in screen:
            problems.append(f'{SETTINGS} must list {key}')

for p in problems:
    print(f'  FAIL  {p}')
if not problems:
    print(f'  OK    {len(programs)} built-in programs, all within the validator\'s limits and up to date')
sys.exit(1 if problems else 0)
