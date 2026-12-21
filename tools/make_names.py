"""Writes third_party/gmprofiler_names.h: every outer name of Tracy gets a prefix of ours. On iOS all extensions land in one program,
and another one may have a Tracy of its own.   python tools/make_names.py   (after a newer Tracy)"""
import pathlib, re

T = pathlib.Path(__file__).resolve().parents[1] / 'source/GMProfiler_gml/extensions/GMProfiler/source/third_party'
names = set()
for f in (T / 'tracy/public').rglob('*'):
    if f.suffix in ('.cpp', '.h', '.hpp'):
        names |= set(re.findall(r'\b(___tracy_\w+)\s*\(', f.read_text(encoding='utf-8', errors='replace')))
out = '// Written by tools/make_names.py: names of Tracy that other libraries could see\n#pragma once\n#define tracy gmprofiler_tracy\n'
out += ''.join(f'#define {n} gmprofiler_{n.lstrip("_")}\n' for n in sorted(names))
(T / 'gmprofiler_names.h').write_text(out, encoding='utf-8', newline='\n')
print(len(names), 'names')
