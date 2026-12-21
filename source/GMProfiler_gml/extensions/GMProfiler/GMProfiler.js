// GMProfiler in browsers. A page can't open a port, so Tracy's viewer can't connect to it. Zones, plots, messages, statistics
// and recordings are the same as in src/core/profiler.cpp, and profiler_start shows the zones in the browser's own tools:
// F12, Performance, record: the track "GMProfiler" (User Timing).
// extensions/GMProfiler/GMProfiler.js is a copy of this file: change it in tools/web and run python tools/web/make_web.py
var GMProfiler_web = (function () {
    'use strict';
    var MAX_DEPTH = 256, MAX_NAMES = 20000, MAX_TEXT = 16000, MAX_SPANS = 4000, MAX_RECORDED = 2000000;
    var BEGIN = 0, END = 1, PLOT = 2, MESSAGE = 3, FRAME = 4;

    var zones = [], zoneNames = new Map(), names = [], nameIndex = new Map();
    var stack = [], depth = 0, stats = false, changed = true, marks = false, canMark = true, marked = new Set(), frameStart = 0;
    var touched = [], touchedBefore = [], now_ = newFrame(0), last = newFrame(0), slowest = newFrame(0), slowestBefore = newFrame(0);
    var windowStart = 0, windowFrames = 0, slowWindow = 0;
    var recording = false, run = 0, limit = 0, chunks = [], recorded = 0, parts = [];
    var problems = new Map();

    function clock() { return performance.now(); }
    function newFrame(at) { return { begin: at, end: at, idle: 0, spans: [] }; }
    function busy(f) { return f.end - f.begin - f.idle; }
    function text(v) { return v === undefined || v === null ? '' : String(v); }
    function rgb(c) {
        c = Number(c);
        if (!(c >= 0 && c <= 0xffffff)) return 0;
        c = Math.floor(c);
        return ((c & 255) << 16) | (c & 0xff00) | (c >> 16);
    }
    function within(v, low, high) { v = Number(v); return !(v >= low) ? low : v > high ? high : Math.floor(v); }
    function problem(what) {
        if (problems.has(what)) problems.set(what, problems.get(what) + 1);
        else if (problems.size < 50) problems.set(what, 1);
    }

    function find(name) {
        if (name.length > 1000) name = name.slice(0, 1000);
        var i = zoneNames.get(name);
        if (i !== undefined) return i;
        if (zones.length >= MAX_NAMES) {
            problem('More than 20000 different zones. Give a zone one name, and put what changes into profiler_text or profiler_value');
            return 0;
        }
        zones.push({
            name: name, group: '', file: '', line: 0, colour: 0, idle: false, open: 0, touched: false, total: 0, self: 0, calls: 0,
            last: 0, sum: 0, sumSelf: 0, sumCalls: 0, worst: 0, ms: 0, selfMs: 0, maxMs: 0, perFrame: 0
        });
        zoneNames.set(name, zones.length - 1);
        return zones.length - 1;
    }
    function keep(name) {
        if (name.length > 1000) name = name.slice(0, 1000);
        var i = nameIndex.get(name);
        if (i !== undefined) return i;
        if (names.length >= MAX_NAMES) { problem('More than 20000 different names of plots and frames'); return 0; }
        names.push(name);
        nameIndex.set(name, names.length - 1);
        return names.length - 1;
    }
    function firstNames() {
        zones = [];
        names = [];
        zoneNames.clear();
        nameIndex.clear();
        find('(too many different zones)');
        keep('(too many different names)');
    }
    firstNames();

    // "gml_Script_find@anon@1018@Swarm@scr_swarm", as _GMFUNCTION_ gives it, becomes "find (Swarm)"
    var shorts = new Map();
    function shortFunction(name) {
        var known = shorts.get(name);
        if (known !== undefined) return known;
        var parts = name.replace(/^gml_(Script|GlobalScript|Object|Room)_(?=.)/, '').split('@').filter(function (p, i) {
            return p !== '' && !/^[0-9]+$/.test(p) && (i === 0 || p !== 'anon');
        });
        known = parts.length === 0 ? '' : parts.length === 1 ? parts[0] : parts[0] + ' (' + parts[1] + ')';
        if (shorts.size < MAX_NAMES) shorts.set(name, known);
        return known;
    }

    function active() { return stats || recording || marks; }

    function begin(name, file, line) {
        if (!active()) {
            if (depth < MAX_DEPTH) { if (stack[depth]) stack[depth].zone = null; else stack[depth] = newOpen(); }
            return ++depth;
        }
        var index = find(name === '' ? '(no name)' : name), z = zones[index];
        if (file !== undefined && index !== 0 && z.line === 0) { z.file = file.slice(0, 1000); z.line = line; }
        if (depth >= MAX_DEPTH) {
            problem('Zones are more than 256 deep. Is one opened in a loop and never closed?');
            return ++depth;
        }
        var o = stack[depth] || (stack[depth] = newOpen());
        depth++;
        o.zone = z;
        o.index = index;
        o.inside = 0;
        o.stats = stats;
        o.marks = marks;
        o.texts = null;
        o.colour = -1;
        o.run = 0;
        if (recording) {
            record(BEGIN, index, 0, null);
            if (recording) { o.run = run; o.event = chunks[chunks.length - 1].events.length - 1; }
        }
        if (stats) z.open++;
        o.begin = clock();
        return depth;
    }
    function newOpen() { return { zone: null, index: 0, inside: 0, stats: false, marks: false, texts: null, colour: -1, run: 0, event: 0, begin: 0 }; }

    function close(leftOpen) {
        depth--;
        if (depth >= MAX_DEPTH) return;
        var o = stack[depth], z = o.zone;
        if (!z) return;
        var now = clock();
        o.zone = null;
        if (leftOpen) problem('The zone "' + z.name + '" was not closed: profiler_end is missing');
        if (o.marks && marks) measure(z, o, now);
        if (recording && o.run === run) record(END, o.index, 0, null);
        if (!o.stats || !stats) return;
        if (z.open > 0) z.open--;
        var length = now - o.begin;
        if (!z.touched) { z.touched = true; touched.push(z); }
        if (z.open === 0) z.total += length;
        z.self += Math.max(length - o.inside, 0);
        z.calls++;
        if (depth > 0) stack[depth - 1].inside += length;
        if (z.idle) now_.idle += length;
        if (now_.spans.length < MAX_SPANS) now_.spans.push({ zone: z, depth: depth, begin: o.begin, end: now });
    }

    // Only for the browser's own tools: they keep the marks that were made while they recorded
    function measure(z, o, now) {
        var more = [];
        if (z.file) more.push(['place', z.file + ':' + z.line]);
        if (o.texts) more.push(['text', o.texts.join('\n')]);
        mark(z.name, o.begin, now, z.idle ? 'secondary-light' : 'primary', z.group || 'Zones', more);
    }
    function mark(name, from, to, colour, track, more) {
        if (!canMark) return;
        try {
            performance.measure(name, {
                start: from, end: to,
                detail: { devtools: { dataType: 'track-entry', color: colour, track: track, trackGroup: 'GMProfiler', properties: more } }
            });
            marked.add(name);
        } catch (e) { canMark = false; } // an old browser
    }

    function record(what, index, value, words) {
        var c = chunks[chunks.length - 1];
        if (c.events.length >= MAX_RECORDED) {
            problem('The recording is full: profiler_frame was not called, so no old frame could be dropped');
            recording = false;
            return;
        }
        c.events.push({ what: what, index: index, time: clock(), value: value, texts: words });
        recorded++;
    }

    function frame() {
        while (depth > 0) close(true);
        var now = clock(), i, z;
        if (marks) {
            mark('Frame', frameStart, now, 'tertiary', 'Frames', []);
            frameStart = now;
            marked.forEach(function (n) { performance.clearMeasures(n); }); // or the browser would keep them all for ever
            marked.clear();
        }
        if (stats) {
            now_.end = now;
            for (i = 0; i < touchedBefore.length; i++) touchedBefore[i].last = 0;
            for (i = 0; i < touched.length; i++) {
                z = touched[i];
                z.last = z.total;
                z.sum += z.total;
                z.sumSelf += z.self;
                z.sumCalls += z.calls;
                z.worst = Math.max(z.worst, z.total);
                z.total = z.self = z.calls = 0;
                z.touched = false;
            }
            touchedBefore = touched;
            touched = [];
            last = now_;
            windowFrames++;
            if (!changed && busy(last) > busy(slowest)) slowest = last;
            now_ = newFrame(now);
            publish(now);
        }
        if (recording) {
            chunks.push({ begin: now, events: [] });
            var oldest = now - limit * 1000;
            while (chunks.length > 1 && (chunks[1].begin < oldest || recorded > MAX_RECORDED)) recorded -= chunks.shift().events.length;
        }
        changed = false;
    }
    function publish(now) {
        if (now - windowStart >= 500 && windowFrames > 0) {
            for (var i = 0; i < zones.length; i++) {
                var z = zones[i];
                z.ms = z.sum / windowFrames;
                z.selfMs = z.sumSelf / windowFrames;
                z.perFrame = z.sumCalls / windowFrames;
                z.maxMs = z.worst;
                z.sum = z.sumSelf = z.sumCalls = z.worst = 0;
            }
            windowStart = now;
            windowFrames = 0;
        }
        if (now - slowWindow >= 3000) {
            slowestBefore = slowest;
            slowest = newFrame(0);
            slowWindow = now;
        }
    }
    function statsEnable(on) {
        if (on === stats) return;
        stats = on;
        changed = true;
        var now = clock(), i;
        for (i = 0; i < zones.length; i++) {
            var z = zones[i];
            z.open = z.total = z.self = z.calls = z.last = z.sum = z.sumSelf = z.sumCalls = z.worst = z.ms = z.selfMs = z.maxMs = z.perFrame = 0;
            z.touched = false;
        }
        for (i = 0; i < Math.min(depth, MAX_DEPTH); i++) stack[i].stats = false;
        touched = [];
        touchedBefore = [];
        now_ = newFrame(now);
        last = newFrame(now);
        slowest = newFrame(0);
        slowestBefore = newFrame(0);
        windowStart = slowWindow = now;
        windowFrames = 0;
    }

    function addText(words) {
        if (depth === 0 || depth > MAX_DEPTH || !stack[depth - 1].zone) return false;
        var o = stack[depth - 1];
        if (o.marks) (o.texts || (o.texts = [])).push(words);
        if (recording && o.run === run) {
            var e = chunks[chunks.length - 1].events[o.event];
            (e.texts || (e.texts = [])).push(words);
        }
        return true;
    }

    function zoneHead(z) { return { name: z.name, colour: z.colour, idle: z.idle }; }

    function build(title) {
        parts = [];
        if (chunks.length === 0) return 0;
        var zero = chunks[0].begin, out = '', i, k;
        out = '{"displayTimeUnit":"ms","otherData":{"made_by":"GMProfiler","title":' + JSON.stringify(title) + '},"traceEvents":[\n' +
            '{"ph":"M","pid":1,"tid":1,"name":"thread_name","args":{"name":"GameMaker"}}';
        function add(kind, time, name, more) {
            var e = { ph: kind, pid: 1, tid: 1, ts: Math.round((time - zero) * 1e6) / 1e3, name: name };
            for (var key in more) e[key] = more[key];
            out += ',\n' + JSON.stringify(e);
        }
        for (i = 0; i < chunks.length; i++) {
            var c = chunks[i], open = [];
            add('i', c.begin, 'frame', { s: 't' });
            for (k = 0; k < c.events.length; k++) {
                var e = c.events[k], z = zones[e.index], more = {};
                if (e.what === BEGIN) {
                    if (z.group) more.cat = z.group;
                    if (z.line > 0) more.loc = z.file + ':' + z.line;
                    if (e.texts) more.args = { text: e.texts.join('\n') };
                    add('B', e.time, z.name, more);
                    open.push(z);
                } else if (e.what === END) {
                    if (open.length === 0) continue;
                    add('E', e.time, z.name, more);
                    open.pop();
                } else if (e.what === PLOT) {
                    more.args = {};
                    more.args[names[e.index]] = e.value;
                    add('C', e.time, names[e.index], more);
                } else add('i', e.time, e.what === MESSAGE ? e.texts[0] : names[e.index], { s: 't' });
                if (out.length > 200000) { parts.push(out); out = ''; }
            }
            var end = c.events.length > 0 ? c.events[c.events.length - 1].time : c.begin;
            while (open.length > 0) add('E', end, open.pop().name, {});
        }
        parts.push(out + '\n]}\n');
        return parts.length;
    }
    function clearRecording() { recording = false; chunks = []; recorded = 0; parts = []; }

    return {
        begin: function (name) { return begin(text(name)); },
        begin_at: function (name, file, line) { return active() ? begin(shortFunction(text(name)), shortFunction(text(file)), within(line, 0, 100000000)) : begin(''); },
        end: function () {
            if (depth === 0) {
                if (active() && !changed) problem('profiler_end without a profiler_begin');
                return 0;
            }
            close(false);
            return 1;
        },
        end_at: function (handle) {
            handle = within(handle, 0, 2000000000);
            if (handle < 1 || handle > depth) return 0;
            while (depth > handle) close(true);
            close(false);
            return 1;
        },
        text: function (v) { return addText(text(v).slice(0, MAX_TEXT)) ? 1 : 0; },
        value: function (v) {
            v = Number(v);
            return addText(isNaN(v) ? 'NaN' : !isFinite(v) ? 'infinity' : String(v)) ? 1 : 0;
        },
        colour: function (c) { return depth > 0 && depth <= MAX_DEPTH && stack[depth - 1].zone ? 1 : 0; },
        frame: function () { frame(); return 0; },
        frame_named: function (name) {
            name = text(name);
            if (name === '') return 0;
            if (!active()) return 1;
            var i = keep(name);
            if (i === 0) return 0;
            if (recording) record(FRAME, i, 0, null);
            return 1;
        },
        plot: function (name, v) {
            name = text(name);
            v = Number(v);
            if (name === '' || !isFinite(v)) return 0;
            if (!recording) return 1;
            var i = keep(name);
            if (i === 0) return 0;
            record(PLOT, i, v, null);
            return 1;
        },
        plot_style: function (name, kind) { return text(name) !== '' && kind >= 0 && kind <= 2 && keep(text(name)) > 0 ? 1 : 0; },
        message: function (words) {
            words = text(words).slice(0, MAX_TEXT);
            if (marks) { var t = clock(); mark(words === '' ? ' ' : words, t, t, 'error', 'Messages', []); }
            if (recording) record(MESSAGE, 0, 0, [words]);
            return 0;
        },
        start: function (network, port) {
            port = Number(port);
            if (!(port >= 0 && port <= 65535) || port !== Math.floor(port)) return -3;
            if (marks) return 0;
            if (typeof performance.measure !== 'function') return -6;
            marks = changed = true;
            frameStart = clock();
            return 0;
        },
        stop: function () { if (marks) { marks = false; changed = true; } return 0; },
        running: function () { return marks ? 1 : 0; },
        active: function () { return active() ? 1 : 0; },
        depth: function () { return depth; },
        memory: function () { return performance.memory && performance.memory.usedJSHeapSize > 0 ? performance.memory.usedJSHeapSize : 0; },
        define: function (name, colour, group, idle) {
            name = text(name);
            if (name === '') return 0;
            var i = find(name);
            if (i === 0) return 0;
            zones[i].colour = rgb(colour);
            zones[i].group = text(group).slice(0, 1000);
            zones[i].idle = !!idle;
            return 1;
        },
        stats_enable: function (on) { statsEnable(!!on); return 0; },
        stats_enabled: function () { return stats ? 1 : 0; },
        zone_ms: function (name) { var i = zoneNames.get(text(name)); return i === undefined ? 0 : zones[i].last; },
        frame_ms: function () { return last.end - last.begin; },
        busy_ms: function () { return busy(last); },
        zones: function (most) {
            var list = zones.filter(function (z) { return z.perFrame > 0; });
            list.sort(function (a, b) { return b.selfMs - a.selfMs; });
            return JSON.stringify(list.slice(0, within(most, 0, 100000)).map(function (z) {
                var o = zoneHead(z);
                o.group = z.group;
                o.ms = z.ms;
                o.self_ms = z.selfMs;
                o.max_ms = z.maxMs;
                o.calls = z.perFrame;
                return o;
            }));
        },
        spans: function (which) {
            var f = !(which > 0) ? last : busy(slowest) >= busy(slowestBefore) ? slowest : slowestBefore;
            var list = f.spans.slice().sort(function (a, b) { return a.begin !== b.begin ? a.begin - b.begin : a.depth - b.depth; });
            return JSON.stringify({
                ms: f.end - f.begin, busy_ms: busy(f), spans: list.map(function (s) {
                    var o = zoneHead(s.zone), from = Math.max(s.begin, f.begin);
                    o.level = s.depth;
                    o.at = from - f.begin;
                    o.ms = s.end - from;
                    return o;
                })
            });
        },
        problems: function () {
            var list = [];
            problems.forEach(function (count, what) { list.push({ text: what, count: count }); });
            problems.clear();
            return JSON.stringify(list);
        },
        record_start: function (seconds) {
            seconds = Number(seconds);
            if (!(seconds > 0 && seconds <= 3600)) return 0;
            clearRecording();
            run++;
            limit = seconds;
            recording = changed = true;
            chunks.push({ begin: clock(), events: [] });
            return 1;
        },
        record_stop: function () { recording = false; return 0; },
        record_clear: function () { clearRecording(); return 0; },
        recording: function () { return recording ? 1 : 0; },
        record_length: function () {
            if (chunks.length === 0) return 0;
            var c = chunks[chunks.length - 1];
            return ((c.events.length > 0 ? c.events[c.events.length - 1].time : c.begin) - chunks[0].begin) / 1000;
        },
        record_build: function (title) { return build(text(title)); },
        record_part: function (i) { i = Number(i); return i >= 0 && i < parts.length ? parts[Math.floor(i)] : ''; },
        // Gives the recording to the player's browser as a downloaded file
        download: function (file) {
            if (parts.length === 0) return 0;
            var a = document.createElement('a'), url = URL.createObjectURL(new Blob(parts, { type: 'application/json' }));
            a.href = url;
            a.download = text(file);
            document.body.appendChild(a);
            a.click();
            a.remove();
            setTimeout(function () { URL.revokeObjectURL(url); }, 60000);
            return 1;
        },
        reset: function () {
            marks = false;
            statsEnable(false);
            clearRecording();
            depth = 0;
            problems.clear();
            changed = true;
            firstNames();
            return 0;
        }
    };
})();

function __EXT_NATIVE__profiler_begin(a) { return GMProfiler_web.begin(a); }
function __EXT_NATIVE__profiler_begin_at(a, b, c) { return GMProfiler_web.begin_at(a, b, c); }
function __EXT_NATIVE__profiler_end() { return GMProfiler_web.end(); }
function __EXT_NATIVE__profiler_end_at(a) { return GMProfiler_web.end_at(a); }
function __EXT_NATIVE__profiler_text(a) { return GMProfiler_web.text(a); }
function __EXT_NATIVE__profiler_value(a) { return GMProfiler_web.value(a); }
function __EXT_NATIVE__profiler_colour(a) { return GMProfiler_web.colour(a); }
function __EXT_NATIVE__profiler_frame() { return GMProfiler_web.frame(); }
function __EXT_NATIVE__profiler_frame_named(a) { return GMProfiler_web.frame_named(a); }
function __EXT_NATIVE__profiler_plot(a, b) { return GMProfiler_web.plot(a, b); }
function __EXT_NATIVE__profiler_info() { return 0; }
function __EXT_NATIVE__profiler_stop() { return GMProfiler_web.stop(); }
function __EXT_NATIVE__profiler_is_running() { return GMProfiler_web.running(); }
function __EXT_NATIVE__profiler_is_connected() { return 0; }
function __EXT_NATIVE__profiler_is_active() { return GMProfiler_web.active(); }
function __EXT_NATIVE__profiler_get_port() { return 0; }
function __EXT_NATIVE__profiler_get_depth() { return GMProfiler_web.depth(); }
function __EXT_NATIVE__profiler_get_memory() { return GMProfiler_web.memory(); }
function __EXT_NATIVE__profiler_get_version() { return 'GMProfiler 1.0.0'; }
function __EXT_NATIVE__profiler_get_tracy_version() { return '0.15.1'; }
function __EXT_NATIVE__profiler_stats_enable(a) { return GMProfiler_web.stats_enable(a); }
function __EXT_NATIVE__profiler_stats_enabled() { return GMProfiler_web.stats_enabled(); }
function __EXT_NATIVE__profiler_get_zone_ms(a) { return GMProfiler_web.zone_ms(a); }
function __EXT_NATIVE__profiler_get_frame_ms() { return GMProfiler_web.frame_ms(); }
function __EXT_NATIVE__profiler_get_busy_ms() { return GMProfiler_web.busy_ms(); }
function __EXT_NATIVE__profiler_record_stop() { return GMProfiler_web.record_stop(); }
function __EXT_NATIVE__profiler_record_clear() { return GMProfiler_web.record_clear(); }
function __EXT_NATIVE__profiler_is_recording() { return GMProfiler_web.recording(); }
function __EXT_NATIVE__profiler_record_length() { return GMProfiler_web.record_length(); }
function __EXT_NATIVE____profiler_start(a, b) { return GMProfiler_web.start(a, b); }
function __EXT_NATIVE____profiler_define(a, b, c, d) { return GMProfiler_web.define(a, b, c, d); }
function __EXT_NATIVE____profiler_plot_style(a, b, c, d) { return GMProfiler_web.plot_style(a, b, c, d); }
function __EXT_NATIVE____profiler_message(a, b, c) { return GMProfiler_web.message(a, b, c); }
function __EXT_NATIVE____profiler_zones(a) { return GMProfiler_web.zones(a); }
function __EXT_NATIVE____profiler_spans(a) { return GMProfiler_web.spans(a); }
function __EXT_NATIVE____profiler_problems() { return GMProfiler_web.problems(); }
function __EXT_NATIVE____profiler_record_start(a) { return GMProfiler_web.record_start(a); }
function __EXT_NATIVE____profiler_record_build(a) { return GMProfiler_web.record_build(a); }
function __EXT_NATIVE____profiler_record_part(a) { return GMProfiler_web.record_part(a); }
function __EXT_NATIVE____profiler_download(a) { return GMProfiler_web.download(a); }
function __EXT_NATIVE____profiler_image() { return 0; }
function __EXT_NATIVE____profiler_reset() { return GMProfiler_web.reset(); }
function __EXT_NATIVE__GMProfiler_invocation_handler() { return 0; }
function __EXT_NATIVE__GMProfiler_queue_buffer() { return 0; }
