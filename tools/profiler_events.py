"""Puts every event of every object into a zone of its own, in a COPY of a GameMaker project. The project itself is only read.

    python profiler_events.py <folder of the project> <folder for the copy> [--skip obj_a,obj_b] [--keep-going]

The copy must not exist yet, or be one that this tool made: it is then made anew. Open it in GameMaker, or build it with Igor.
Zones are called "obj_enemy: Step". An event that ends early with exit or return ends its zone too. Code that the tool is not
sure about stays as it was, and is named at the end.
"""
import argparse
import pathlib
import re
import shutil
import sys

MARK = '.made_by_profiler_events'
SKIP_FOLDERS = {'.git', '.svn', 'output', 'options/_temp'}
EVENTS = {'Create': 'Create', 'Destroy': 'Destroy', 'CleanUp': 'Clean Up', 'PreCreate': 'Pre Create'}
STEP = {0: 'Step', 1: 'Begin Step', 2: 'End Step'}
DRAW = {0: 'Draw', 64: 'Draw GUI', 65: 'Resize', 72: 'Draw Begin', 73: 'Draw End', 74: 'Draw GUI Begin', 75: 'Draw GUI End', 76: 'Pre-Draw', 77: 'Post-Draw'}
OTHER = {4: 'Room Start', 5: 'Room End', 2: 'Game Start', 3: 'Game End', 7: 'Animation End', 0: 'Outside Room', 1: 'Intersect Boundary',
         30: 'Close Button', 62: 'Async HTTP', 68: 'Async Networking', 69: 'Async Steam', 70: 'Async Social', 72: 'Async Save/Load', 75: 'Async System',
         73: 'Async Audio Recording', 74: 'Async Audio Playback', 76: 'Broadcast Message', 60: 'Async Image Loaded', 63: 'Async Dialog', 66: 'Async In-App Purchase',
         67: 'Async Cloud', 71: 'Async Push Notification', 80: 'Async Audio Playback Ended'}
TOKEN = re.compile(r'''
    (?P<space>\s+)
  | (?P<comment>//[^\n]*|/\*.*?(?:\*/|\Z))
  | (?P<string>@"[^"]*"|@'[^']*'|"(?:\\.|[^"\\\n])*")
  | (?P<template>\$")
  | (?P<macro>\#(?:macro|region|endregion|define)\b(?:[^\n]*\\\r?\n)*[^\n]*)
  | (?P<word>[A-Za-z_][A-Za-z0-9_]*)
  | (?P<other>.)
''', re.X | re.S)


class Unsure(Exception):
    pass


def tokens(text):
    """(kind, text) of each piece. A template string is one piece, with what is inside its braces"""
    out, at = [], 0
    while at < len(text):
        m = TOKEN.match(text, at)
        kind, piece, at = m.lastgroup, m.group(), m.end()
        if kind == 'template':
            depth = 0
            while True:
                if at >= len(text):
                    raise Unsure('a template string without an end')
                c = text[at]
                if depth == 0 and c == '\\':
                    piece, at = piece + text[at:at + 2], at + 2
                    continue
                if depth > 0 and c == '"':
                    inner = re.compile(r'"(?:\\.|[^"\\\n])*"').match(text, at)
                    if not inner:
                        raise Unsure('a template string that is hard to read')
                    piece, at = piece + inner.group(), inner.end()
                    continue
                piece, at = piece + c, at + 1
                if c == '{':
                    depth += 1
                elif c == '}':
                    depth = max(0, depth - 1)
                elif c == '"' and depth == 0:
                    break
            kind = 'string'
        out.append((kind, piece))
    return out


def macros(folder):
    """Names of macros with exit or return in them: they can end an event where nobody sees it"""
    found = set()
    for f in folder.rglob('*.gml'):
        text = f.read_text(encoding='utf-8-sig', errors='replace')
        for name, body in re.findall(r'^[ \t]*#macro[ \t]+(?:\w+:)?(\w+)((?:[^\n]*\\\r?\n)*[^\n]*)', text, re.M):
            if re.search(r'\b(exit|return)\b', body):
                found.add(name)
    return found


def instrument(code, zone, risky=frozenset()):
    """The code of an event, inside a zone"""
    parts = tokens(code)
    solid = [i for i, (k, _) in enumerate(parts) if k not in ('space', 'comment')]
    order = {i: n for n, i in enumerate(solid)}
    out = []
    functions = []      # depth of the braces at which each function's body ends
    depth, waiting, round_depth = 0, False, 0
    skip_to = -1
    for i, (kind, piece) in enumerate(parts):
        if i <= skip_to:
            continue
        if kind == 'word':
            if piece in risky:
                raise Unsure(f'the macro {piece} has an exit or return in it')
            if piece in ('function', 'constructor'):
                waiting = True
                round_depth = 0
            elif piece in ('exit', 'return') and not functions:
                if waiting:
                    raise Unsure(f'{piece} at an unusual place')
                n = order[i] + 1
                following = parts[solid[n]] if n < len(solid) else ('other', ';')
                if piece == 'return' and following[1] != ';' and following[1] != '}':
                    raise Unsure('an event that returns a value')
                end = ''
                if following[1] == ';':
                    skip_to = solid[n] if n < len(solid) else i
                    end = ''.join(p for k, p in parts[i + 1:skip_to] if k == 'comment' or '\n' in p)
                out.append('{ profiler_end_at(__profiler_zone); ' + piece + '; }' + end)
                continue
        elif kind == 'other':
            if piece == '(' and waiting:
                round_depth += 1
            elif piece == ')' and waiting:
                round_depth -= 1
            elif piece == '{':
                depth += 1
                if waiting and round_depth == 0:
                    functions.append(depth)
                    waiting = False
            elif piece == '}':
                if functions and functions[-1] == depth:
                    functions.pop()
                depth -= 1
        elif kind == 'macro' and piece.startswith('#define'):
            raise Unsure('#define inside an event')
        out.append(piece)
    if depth != 0 or functions or waiting:
        raise Unsure('braces that do not match')
    # on the first line, so that the line numbers of error messages stay the same
    first = f'var __profiler_zone = profiler_begin("{zone}"); '
    if code.lstrip('\ufeff \t').startswith('#'):
        first += '\n'
    return first + ''.join(out).lstrip('\ufeff') + '\nprofiler_end_at(__profiler_zone);\n'


def event_name(file):
    kind, _, number = file.stem.partition('_')
    number_or_name = int(number) if number.isdigit() else number
    if kind == 'Step':
        return STEP.get(number_or_name, file.stem)
    if kind == 'Draw':
        return DRAW.get(number_or_name, file.stem)
    if kind == 'Other':
        return f'User Event {number_or_name - 10}' if number.isdigit() and 10 <= number_or_name <= 25 else OTHER.get(number_or_name, file.stem)
    if kind == 'Alarm':
        return f'Alarm {number}'
    if kind == 'Collision':
        return f'Collision with {number}'
    return EVENTS.get(kind, file.stem.replace('_', ' '))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('project', type=pathlib.Path)
    ap.add_argument('copy', type=pathlib.Path)
    ap.add_argument('--skip', default='', help='objects to leave as they are, with commas between them')
    a = ap.parse_args()
    src, dst = a.project.resolve(), a.copy.resolve()
    if not list(src.glob('*.yyp')):
        sys.exit(f'{src} is no GameMaker project: it has no .yyp file')
    if dst == src or src in dst.parents or dst in src.parents:
        sys.exit('The copy must be outside the project')
    if dst.exists() and any(dst.iterdir()):
        if not (dst / MARK).exists():
            sys.exit(f'{dst} has files in it that this tool did not make. Choose another folder')
        shutil.rmtree(dst)
    if not (src / 'extensions/GMProfiler').exists():
        sys.exit('The project does not have GMProfiler in it yet: import it first')
    shutil.copytree(src, dst, ignore=lambda d, names: [n for n in names if n in SKIP_FOLDERS], dirs_exist_ok=True)
    (dst / MARK).write_text('Made by tools/profiler_events.py: do not work in this copy, it is made anew every time.\n')
    skip = {'obj_profiler'} | set(filter(None, a.skip.split(',')))
    risky = macros(dst)
    done, left = 0, []
    for f in sorted((dst / 'objects').glob('*/*.gml')):
        name = f.parent.name
        if name in skip or f.stem.startswith('PreCreate'):
            continue
        raw = f.read_bytes().decode('utf-8-sig', errors='surrogateescape')
        if not raw.strip():
            continue
        try:
            text = instrument(raw, f'{name}: {event_name(f)}', risky)
        except Unsure as why:
            left.append(f'{name}/{f.name}: {why}')
            continue
        f.write_bytes(text.encode('utf-8', errors='surrogateescape'))
        done += 1
    print(f'{done} events are in zones now, in {dst}')
    for line in left:
        print('  left as it was:', line)


if __name__ == '__main__':
    main()
