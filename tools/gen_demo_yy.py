"""Writes the demo's .yy files and GMProfiler.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMProfiler_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Step_1": (1, 3), "Draw_64": (64, 8), "Draw_75": (75, 8), "Draw_76": (76, 8), "Draw_77": (77, 8), "CleanUp_0": (0, 12)}


def make_object(name, **more):
    d = os.path.join(G, 'objects', name)
    write(os.path.join(d, name + '.yy'), object_yy(name, [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None, **more))


make_object('obj_pf_app')
make_object('obj_profiler', persistent='true', folder='GMProfiler')
white_sprite(os.path.join(G, 'sprites', 'spr_profiler'))
SCRIPTS = ["scr_pf_demo", "scr_pf_pages", "scr_pf_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'scripts', 'GMProfiler_Tools', 'GMProfiler_Tools.yy'), script_yy('GMProfiler_Tools').replace('{"name":"Scripts","path":"folders/Demo/Scripts.yy",}', '{"name":"GMProfiler","path":"folders/GMProfiler.yy",}'))
write(os.path.join(G, 'rooms', 'rm_pf_demo', 'rm_pf_demo.yy'), room_yy('rm_pf_demo', ['obj_pf_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMProfiler", "extensions/GMProfiler/GMProfiler.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMProfiler_API", "GMProfiler_Tools"] + SCRIPTS]
res += [(o, f"objects/{o}/{o}.yy") for o in ["obj_profiler", "obj_pf_app"]] + [("rm_pf_demo", "rooms/rm_pf_demo/rm_pf_demo.yy"), ("spr_profiler", "sprites/spr_profiler/spr_profiler.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_pf", "fnt_profiler"]]  # tools/make_fonts.py
write(os.path.join(G, 'GMProfiler.yyp'), project_yy('GMProfiler', res, ['rm_pf_demo']))
print('ok', len(res), 'resources')
