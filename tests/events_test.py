"""python tests/events_test.py [folder of a GameMaker project, to try all its events]"""
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'tools'))
import profiler_events as pe

E = '{ profiler_end_at(__profiler_zone); exit; }'
R = '{ profiler_end_at(__profiler_zone); return; }'
CASES = [
    ('x = 1;', 'x = 1;'),
    ('if (a) exit;\nb();', f'if (a) {E}\nb();'),
    ('if (a) exit; else b();', f'if (a) {E} else b();'),
    ('if a exit\nb()', f'if a {E}\nb()'),
    ('if (a) { exit }', f'if (a) {{ {E} }}'),
    ('if (a) return;', f'if (a) {R}'),
    ('f = function(_x) { if (_x) return 1; exit; };\nif (g) exit;', f'f = function(_x) {{ if (_x) return 1; exit; }};\nif (g) {E}'),
    ('function T(_a = {x: 1}) constructor { static g = function() { return 2; } if (a) exit; }\nexit;',
     f'function T(_a = {{x: 1}}) constructor {{ static g = function() {{ return 2; }} if (a) exit; }}\n{E}'),
    ('// exit;\n/* exit; */ s = "exit;"; t = @"a\\"; u = $"x {f("exit;")} exit; {$ff}";', None),
    ('with (o) { if (a) exit; }', f'with (o) {{ if (a) {E} }}'),
    ('switch (a) { case 1: exit; default: b(); }', f'switch (a) {{ case 1: {E} default: b(); }}'),
    ('var exit_now = 1; exits(); _return = 2;', None),
    ('exit; // away', f'{E} // away'),
    ('exit', E),
    ('a();\n#macro STOP \\\n  exit\nif (b) exit;', f'a();\n#macro STOP \\\n  exit\nif (b) {E}'),
    ("a = @'exit\n'; if (b) exit;", f"a = @'exit\n'; if (b) {E}"),
]
UNSURE = ['if (a) return 5;', '#define A', 'LEAVE;', 'if (a) {', 'a = $"x {b']
bad = 0
for code, wanted in CASES:
    got = pe.instrument(code, 'z', {'LEAVE'})
    want = 'var __profiler_zone = profiler_begin("z"); ' + (code if wanted is None else wanted) + '\nprofiler_end_at(__profiler_zone);\n'
    if got != want:
        bad += 1
        print('FAILED', repr(code), '\n   got ', repr(got), '\n   want', repr(want))
for code in UNSURE:
    try:
        pe.instrument(code, 'z', {'LEAVE'})
        bad += 1
        print('FAILED: should be left alone:', repr(code))
    except pe.Unsure:
        pass
assert pe.event_name(pathlib.Path('Draw_64.gml')) == 'Draw GUI' and pe.event_name(pathlib.Path('Other_12.gml')) == 'User Event 2'
assert pe.event_name(pathlib.Path('Collision_obj_wall.gml')) == 'Collision with obj_wall' and pe.event_name(pathlib.Path('Alarm_3.gml')) == 'Alarm 3'
assert pe.instrument('#region a\n#endregion', 'z').startswith('var __profiler_zone = profiler_begin("z"); \n#region')
for folder in sys.argv[1:]:
    folder = pathlib.Path(folder)
    risky, n, left = pe.macros(folder), 0, []
    for f in sorted((folder / 'objects').glob('*/*.gml')):
        text = f.read_text(encoding='utf-8-sig', errors='replace')
        try:
            out = pe.instrument(text, 'z', risky)
            n += 1
            # nothing else may change
            back = re.sub(r'\{ profiler_end_at\(__profiler_zone\); (exit|return); \}', r'\1;', out)
            if re.sub(r'[\s;]', '', back) != re.sub(r'[\s;]', '', 'var __profiler_zone = profiler_begin("z"); ' + text + 'profiler_end_at(__profiler_zone);'):
                bad += 1
                print('FAILED: changed too much:', f)
        except pe.Unsure as why:
            left.append(f'{f.parent.name}/{f.name}: {why}')
    print(f'{folder.name}: {n} events, left alone: {left}')
print(f'{len(CASES) + len(UNSURE)} cases', 'FAILED' if bad else 'ok')
print('RESULT=FAIL' if bad else 'RESULT=PASS')
sys.exit(bad != 0)
