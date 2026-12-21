// The browser part alone, in Node: node tests/web_test.mjs   The same questions as tests/core_test.cpp asks the C++ part
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const src = fs.readFileSync(root + '/source/GMProfiler_gml/extensions/GMProfiler/GMProfiler.js', 'utf8');
const names = [...src.matchAll(/^function __EXT_NATIVE__(\w+)/gm)].map(m => m[1]);
const g = new Function(src + '; return {' + names.map(n => `${n}: __EXT_NATIVE__${n}`).join(',') + '};')();
let passed = 0, failed = 0;
const ok = (good, what) => { good ? passed++ : (failed++, console.log('FAILED', what)); };
const work = ms => { const t = performance.now() + ms; while (performance.now() < t); };
const count = (t, p) => t.split(p).length - 1;

ok(g.profiler_is_active() === 0 && g.profiler_begin('a') === 1 && g.profiler_begin('b') === 2, 'handles while off');
ok(g.profiler_text('x') === 0 && g.profiler_end() === 1 && g.profiler_end() === 1 && g.profiler_end() === 0, 'ends while off');
g.profiler_frame();
ok(g.__profiler_problems() === '[]', 'no complaints while off');
g.__profiler_define('Wait', 0x808080, '', true);
g.__profiler_define('Enemies', 0x0088ff, 'AI', false);
g.profiler_begin('early');
g.profiler_stats_enable(true);
ok(g.profiler_end() === 1, 'zone from before');
g.profiler_end();
g.profiler_frame();
ok(g.__profiler_problems() === '[]', 'switching on inside a zone is no mistake');
for (let i = 0; i < 80; i++) {
    g.profiler_begin('Enemies'); work(2);
    g.profiler_begin('Path'); work(3); g.profiler_end();
    g.profiler_begin('Path'); work(1); g.profiler_end();
    g.profiler_end();
    g.profiler_begin('Wait'); work(i === 60 ? 30 : 10); g.profiler_end();
    g.profiler_frame();
}
ok(g.profiler_get_zone_ms('Enemies') >= 6 && g.profiler_get_zone_ms('Path') >= 4 && g.profiler_get_zone_ms('Path') < 6 && g.profiler_get_zone_ms('?') === 0, 'zone times');
ok(g.profiler_get_frame_ms() >= 16 && g.profiler_get_busy_ms() < 9, 'waiting is not work');
let z = JSON.parse(g.__profiler_zones(10));
ok(z.map(a => a.name).join() === 'Wait,Path,Enemies' && z[1].calls === 2 && z[2].group === 'AI' && z[0].idle === true && z[2].colour === 0xff8800, 'list of zones');
let f = JSON.parse(g.__profiler_spans(0));
ok(f.spans.length === 4 && f.spans[1].level === 1 && f.spans[0].name === 'Enemies', 'timeline');
const h = g.profiler_begin('outer'); g.profiler_begin('forgotten');
ok(g.profiler_end_at(h) === 1 && g.profiler_get_depth() === 0 && g.profiler_end_at(h) === 0 && g.profiler_end_at(NaN) === 0, 'end_at');
g.profiler_begin('lost'); g.profiler_frame(); g.profiler_end();
ok(JSON.parse(g.__profiler_problems()).length === 3, 'problems');
for (let i = 0; i < 300; i++) g.profiler_begin('deep');
for (let i = 0; i < 300; i++) ok(g.profiler_end() === 1, 'deep');
ok(g.__profiler_problems().includes('256'), 'too deep');
g.profiler_stats_enable(false);
ok(g.__profiler_record_start(0) === 0 && g.__profiler_record_build('x') === 0 && g.__profiler_record_start(10) === 1, 'record');
g.profiler_begin_at('obj_a_Step_0', 'obj_a/Step_0', 12); g.profiler_text('wave "3" é😀'); g.profiler_value(7); g.profiler_end();
g.profiler_plot('fps', 59.5); g.__profiler_message('Boss \\ arrives', 0, 2); g.profiler_frame_named('Physics'); g.profiler_frame();
g.profiler_begin('open at the end'); g.profiler_record_stop(); g.profiler_end();
let all = ''; const n = g.__profiler_record_build('test'); for (let i = 0; i < n; i++) all += g.__profiler_record_part(i);
const events = JSON.parse(all).traceEvents;
ok(count(all, '"ph":"B"') === 2 && count(all, '"ph":"E"') === 2 && events.some(e => e.loc === 'obj_a/Step_0:12' && e.args.text === 'wave "3" é😀\n7'), 'recording');
if (process.argv[2]) fs.writeFileSync(process.argv[2], all);
g.__profiler_record_start(10);
const shorts = [['gml_Script_find@anon@1018@DemoSwarmPage@scr_pf_pages', 'find (DemoSwarmPage)'], ['gml_Object_obj_enemy_Step_0', 'obj_enemy_Step_0'], ['anon@52@scr_a', 'anon (scr_a)'],
    ['@@', '(no name)'], ['gml_Script_', 'gml_Script_'], ['a@', 'a'], ['f@anon@1@g@anon@2@h', 'f (g)']];
for (const s of shorts) { g.profiler_begin_at(s[0], 'f', 1); g.profiler_end(); }
g.__profiler_record_build('');
ok(JSON.parse(g.__profiler_record_part(0)).traceEvents.filter(e => e.ph === 'B').every((e, i) => e.name === shorts[i][1]), 'short names');
g.profiler_record_clear();
ok(g.__profiler_start(false, -1) === -3 && g.__profiler_start(false, 0) === 0 && g.profiler_is_running() === 1, 'start');
g.profiler_begin('marked'); g.profiler_text('hello'); g.profiler_end();
const m = performance.getEntriesByName('marked');
ok(m.length === 1 && m[0].detail.devtools.trackGroup === 'GMProfiler' && m[0].detail.devtools.properties[0][1] === 'hello', 'User Timing');
g.profiler_frame();
ok(performance.getEntriesByType('measure').length === 0, 'marks are cleared');
g.__profiler_reset();
ok(g.profiler_is_active() === 0, 'reset');
for (const [what, on] of [['off', 0], ['statistics', 1]]) {
    g.profiler_stats_enable(on);
    let best = 1e9;
    for (let r = 0; r < 50; r++) { const t = performance.now(); for (let i = 0; i < 2000; i++) { g.profiler_begin('Enemies'); g.profiler_end(); } best = Math.min(best, performance.now() - t); g.profiler_frame(); }
    console.log(`${what}: ${(best / 2000 * 1e6).toFixed(0)} ns a zone`);
}
console.log(`${passed} passed, ${failed} failed\nRESULT=${failed ? 'FAIL' : 'PASS'}`);
process.exitCode = failed ? 1 : 0;
