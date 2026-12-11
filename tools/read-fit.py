#!/usr/bin/env python3
"""Print what a recorded session's FIT file holds: its laps, its sums and the app's own fields.

    python3 tools/read-fit.py <activity.fit> [--records]

For checking a recording, from the simulator (GARMIN/Activities in its file system) or from a watch
(GARMIN/Activity over USB). --records lists every second too. A field nothing was written in is left
out. Reads the FIT format's own layout: pure Python, no FIT library.
"""
import struct
import sys

# base type: (struct letter, size, the value that means nothing)
TYPES = {0x00: ('B', 1, 0xFF), 0x01: ('b', 1, 0x7F), 0x02: ('B', 1, 0xFF), 0x83: ('h', 2, 0x7FFF),
         0x84: ('H', 2, 0xFFFF), 0x85: ('i', 4, 0x7FFFFFFF), 0x86: ('I', 4, 0xFFFFFFFF), 0x07: ('s', 1, None),
         0x88: ('f', 4, None), 0x89: ('d', 8, None), 0x0A: ('B', 1, 0), 0x8B: ('H', 2, 0), 0x8C: ('I', 4, 0),
         0x0D: ('B', 1, 0xFF)}
SESSION, LAP, RECORD, FIELD = 18, 19, 20, 206
NAMES = {18: 'session', 19: 'lap', 20: 'record'}
# The fields Garmin itself writes that say something here: {message: {number: (name, scale)}}.
OWN = {SESSION: {5: ('sport', 1), 6: ('sub_sport', 1), 8: ('timer_s', 1000), 7: ('elapsed_s', 1000), 16: ('avg_hr', 1), 17: ('max_hr', 1)},
       LAP: {8: ('timer_s', 1000), 7: ('elapsed_s', 1000), 15: ('avg_hr', 1), 16: ('max_hr', 1)},
       RECORD: {253: ('t', 1), 3: ('hr', 1)}}


def value(data, base, order):
    letter, size, nothing = TYPES.get(base, ('B', 1, None))
    if letter == 's':
        return data.split(b'\0')[0].decode('utf-8', 'replace') or None
    got = struct.unpack(f'{order}{len(data) // size}{letter}', data[:len(data) // size * size])
    got = [None if v == nothing or v != v else v for v in got]
    return got[0] if len(got) == 1 else got


def messages(data):
    """Each data message as (number, {name: value}), the developer fields under their own names."""
    head, size = data[0], struct.unpack('<I', data[4:8])[0]
    at, end, layouts, described, clock = head, head + size, {}, {}, 0
    while at < end:
        header = data[at]
        at += 1
        local = header >> 5 & 3 if header & 0x80 else header & 0x0F
        if not header & 0x80 and header & 0x40:
            order = '>' if data[at + 1] else '<'
            number, count = struct.unpack(order + 'HB', data[at + 2:at + 5])
            at += 5
            own = [tuple(data[at + 3 * i:at + 3 * i + 3]) for i in range(count)]
            at += 3 * count
            added = []
            if header & 0x20:
                added = [tuple(data[at + 1 + 3 * i:at + 4 + 3 * i]) for i in range(data[at])]
                at += 1 + 3 * len(added)
            layouts[local] = (number, order, own, added)
            continue
        number, order, own, added = layouts[local]
        raw, out = {}, {}
        for field, length, base in own:
            raw[field] = value(data[at:at + length], base, order)
            at += length
        for field, length, index in added:
            name, base, units = described.get((index, field), (f'developer {field}', 0x0D, ''))
            got = value(data[at:at + length], base, order)
            at += length
            if got is not None:
                out[name + (f' ({units})' if units else '')] = round(got, 2) if isinstance(got, float) else got
        if raw.get(253) is not None:
            clock = raw[253]
        elif header & 0x80:
            # A compressed header carries the time's last five bits, and the layout has no time.
            clock += (header - clock) & 0x1F
            raw[253] = clock
        if number == FIELD:
            described[raw[0], raw[1]] = (raw[3], raw[2], raw.get(8) or '')
        elif number in OWN:
            for field, (name, scale) in OWN[number].items():
                if raw.get(field) is not None:
                    out[name] = raw[field] / scale if scale != 1 else raw[field]
        yield number, out


def main(args):
    if not args or args[0].startswith('-'):
        sys.exit(__doc__.split('\n\n')[1].strip())
    data = open(args[0], 'rb').read()
    if data[8:12] != b'.FIT':
        sys.exit(f'{args[0]}: not a FIT file')
    records = 0
    for number, fields in messages(data):
        records += number == RECORD
        if number in (LAP, SESSION) or number == RECORD and '--records' in args:
            print(f'{NAMES[number]:8}' + '  '.join(f'{k}={v}' for k, v in fields.items()))
    print(f'{records} records')


if __name__ == '__main__':
    main(sys.argv[1:])
