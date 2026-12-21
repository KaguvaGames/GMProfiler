// The pages of the demo. Each one has title, done and log (for the autotest), step, draw and clean.

/// A swarm that follows the mouse: the more dots, the more time the search for neighbours takes
function DemoSwarmPage(_auto) constructor
{
    title = "A small game";
    done = false;
    log = [];
    auto = _auto;
    count = 120;
    dots = [];
    clock = 0;
    waited = 0;
    seen = 0;
    slow = false;
    forget = false;
    note = "";
    note_until = 0;
    profiler_auto(true);
    profiler_overlay(true, { left: 806, top: 72, scale: 1 });
    profiler_define("Swarm", #ffb454, "Demo");
    profiler_define("find (DemoSwarmPage)", #ff8f7a, "Demo"); // the name that PROFILE_FUNCTION gives it
    profiler_define("Move", #9db4ff, "Demo");
    profiler_define("Draw dots", #6fe0d2, "Demo");
    if (_auto)
    {
        profiler_screenshots(10);
        profiler_start(false, 0, true);
        profiler_record_start(5);
    }

    static say = function(_text)
    {
        note = _text;
        note_until = current_time + 6000;
    };
    static find = function()
    {
        PROFILE_FUNCTION;
        var _n = array_length(dots);
        for (var _i = 0; _i < _n; _i++)
        {
            var _a = dots[_i], _px = 0, _py = 0;
            for (var _k = 0; _k < _n; _k++)
            {
                var _b = dots[_k], _dx = _a.x - _b.x, _dy = _a.y - _b.y, _d = _dx * _dx + _dy * _dy;
                if (_d > 900 || _d == 0) continue;
                _px += _dx * (900 - _d);
                _py += _dy * (900 - _d);
            }
            _a.px = _px;
            _a.py = _py;
        }
        PROFILE_END();
    };
    static step = function(_seconds)
    {
        clock += _seconds;
        while (array_length(dots) < count) array_push(dots, { x: random_range(60, 740), y: random_range(110, 560), vx: 0, vy: 0, px: 0, py: 0 });
        if (array_length(dots) > count) array_resize(dots, count);
        var _mx = 400 + cos(clock) * 220, _my = 330 + sin(clock * 1.7) * 150;
        if (demo_mouse_in(24, 72, 760, 520) && !auto) { _mx = device_mouse_x_to_gui(0); _my = device_mouse_y_to_gui(0); }

        profiler_begin("Swarm");
        profiler_value(count);
        find();
        profiler_zone("Move", function()
        {
            for (var _i = 0; _i < array_length(dots); _i++)
            {
                var _d = dots[_i];
                _d.x = clamp(_d.x + _d.vx, 34, 774);
                _d.y = clamp(_d.y + _d.vy, 82, 582);
            }
        });
        for (var _i = 0; _i < array_length(dots); _i++)
        {
            var _d = dots[_i];
            _d.vx = clamp(_d.vx * 0.94 + (_mx - _d.x) * 0.0012 + _d.px * 0.00003, -8, 8);
            _d.vy = clamp(_d.vy * 0.94 + (_my - _d.y) * 0.0012 + _d.py * 0.00003, -8, 8);
        }
        if (slow)
        {
            slow = false;
            profiler_message("A slow frame, on purpose", #ff6b6b, ProfilerSeverity.Warning);
            profiler_zone("Slow on purpose", function() { var _t = get_timer() + 60000; while (get_timer() < _t) {} }, #ff6b6b);
        }
        if (forget)
        {
            forget = false;
            profiler_begin("Forgotten");
        }
        else profiler_end();
        profiler_plot("dots", count);

        if (!auto) return;
        // the autotest: a slow frame, and a while for tracy-capture to come
        waited += _seconds;
        if (profiler_is_connected())
        {
            seen++;
            if (seen == 20 || seen == 60) slow = true;
            if (seen == 40) profiler_message("Hello from GameMaker");
        }
        var _patience = os_browser == browser_not_a_browser ? 20 : 3;
        if (!done && (seen >= 200 || (seen > 0 && !profiler_is_connected()) || waited > _patience))
        {
            done = true;
            if (seen == 0) slow = true; // something to see in the overlay
            log = [ $"viewer: {seen} frames with Tracy connected, port {profiler_get_port()}, recorded {string_format(profiler_record_length(), 1, 2)} s"];
            if (os_browser == browser_not_a_browser) array_push(log, $"recording saved: {profiler_error_text(profiler_record_save("gmprofiler_autotest_record.json"))}");
            array_push(log, "zones:\n" + profiler_report(12));
        }
    };
    static draw = function()
    {
        demo_round(24, 72, 760, 520, DEMO_PANEL, 18);
        profiler_begin("Draw dots");
        for (var _i = 0; _i < array_length(dots); _i++) demo_dot(dots[_i].x, dots[_i].y, 7, _i mod 3 == 0 ? DEMO_HOT : DEMO_COOL);
        profiler_end();
        count = round(demo_slider("dots", 40, 606, 330, "Dots", count, 20, 400, 0));
        if (demo_button(398, 604, 186, 48, "Slow frame", false, 22)) slow = true;
        if (demo_button(598, 604, 186, 48, "Forget an end", false, 22)) forget = true;
        var _on = profiler_is_running(), _web = os_browser != browser_not_a_browser;
        if (demo_button(24, 662, 364, 48, _web ? (_on ? "Browser marks: on" : "Browser marks: off") : (_on ? $"Tracy: port {profiler_get_port()}" : "Open the port for Tracy"), _on, 22))
        {
            if (_on) profiler_stop();
            else
            {
                var _error = profiler_start(false, 0, true);
                if (_error == ProfilerError.Ok) say(_web ? "F12, Performance, record: the track GMProfiler" : "Start Tracy's viewer on this computer and press Connect");
                else say("Tracy: " + profiler_error_text(_error));
            }
        }
        var _recording = profiler_is_recording();
        if (demo_button(398, 662, 386, 48, _recording ? "Save the last 10 seconds" : "Record", _recording, 22))
        {
            if (!_recording) profiler_record_start(10);
            else
            {
                profiler_record_stop();
                var _error = profiler_record_save("profile.json");
                say(_error == ProfilerError.Ok ? (_web ? "Saved in your downloads: profile.json" : "Saved: profile.json in the game's save folder") : "Recording: " + profiler_error_text(_error));
            }
        }
        if (current_time < note_until) demo_text(404, 556, note, DEMO_TEXT, 22, fa_center);
    };
    static clean = function()
    {
        profiler_overlay(false);
        profiler_screenshots(0);
        profiler_auto(false);
        profiler_record_clear();
        profiler_stop();
    };
}

/// How long 1 zone takes: loops of 5000 zones, the fastest round counts, the time of the empty loop is taken away
function DemoCostPage(_rounds) constructor
{
    title = "What a zone costs";
    done = false;
    log = [];
    rounds = _rounds;
    round_now = 0;
    names = ["Empty loop", "PROFILE_BEGIN and PROFILE_END in a build with PROFILER_ON false", "profiler_begin and profiler_end, nobody looks",
        "the same, with the port open and nobody connected", "with the overlay (statistics)", "while recording", "profiler_zone with a function, nobody looks", "profiler_plot, nobody looks"];
    best = array_create(8, 1000000);

    static measure = function(_what)
    {
        var _n = 5000, _t = 0;
        switch (_what)
        {
            case 4: profiler_stats_enable(true); break;
            case 5: profiler_record_start(1); break;
        }
        repeat (1000)
        {
            profiler_begin("Zone");
            profiler_end();
        }
        switch (_what)
        {
            case 0:
                _t = get_timer();
                for (var _i = 0; _i < _n; _i++) {}
                break;
            case 1:
                _t = get_timer();
                for (var _i = 0; _i < _n; _i++)
                {
                    DEMO_OFF_BEGIN("Zone");
                    DEMO_OFF_END();
                }
                break;
            case 6:
                static _work = function() {};
                _t = get_timer();
                for (var _i = 0; _i < _n; _i++) profiler_zone("Zone", _work);
                break;
            case 7:
                _t = get_timer();
                for (var _i = 0; _i < _n; _i++) profiler_plot("Zone", _i);
                break;
            default:
                _t = get_timer();
                for (var _i = 0; _i < _n; _i++)
                {
                    profiler_begin("Zone");
                    profiler_end();
                }
        }
        _t = get_timer() - _t;
        profiler_stats_enable(false);
        profiler_record_clear();
        return _t / _n * 1000;
    };
    static step = function(_seconds)
    {
        if (done) return;
        // one kind in each frame. The one with the open port comes last, and half a second after opening it
        var _what = round_now < rounds * 8 ? round_now mod 8 : 3;
        if (round_now == rounds * 8)
        {
            if (os_browser == browser_not_a_browser) profiler_start(false, 0, true);
        }
        else if (round_now > rounds * 8 + 30 || (_what != 3 && round_now >= 8)) best[_what] = min(best[_what], measure(_what));
        round_now++;
        if (round_now < rounds * 9 + 31) return;
        done = true;
        profiler_stop();
        array_push(log, $"cost of a zone in nanoseconds, {pf_kind()}:");
        for (var _i = 0; _i < 8; _i++) array_push(log, $"  {string_format(shown(_i), 6, 0)}  {names[_i]}");
    };
    static shown = function(_i) { return max(0, _i == 0 ? best[0] : best[_i] - best[0]); };
    static draw = function()
    {
        demo_round(120, 90, 1040, 500, DEMO_PANEL, 18);
        var _most = 1;
        for (var _i = 0; _i < 8; _i++) if (best[_i] < 1000000) _most = max(_most, shown(_i));
        for (var _i = 0; _i < 8; _i++)
        {
            var _y = 108 + _i * 59, _here = best[_i] < 1000000;
            demo_text(150, _y, names[_i], DEMO_TEXT, 22);
            demo_text(1130, _y, _here ? $"{string_format(shown(_i), 1, 0)} ns" : "...", DEMO_HOT, 24, fa_right);
            demo_round(150, _y + 36, 980, 6, DEMO_LINE, 4);
            if (_here) demo_round(150, _y + 36, max(6, 980 * shown(_i) / _most), 6, DEMO_COOL, 4);
        }
        demo_text(DEMO_W / 2, 606, $"{pf_kind()}, best of {rounds} rounds. The empty loop is taken away from the others.", DEMO_SOFT, 24, fa_center);
        demo_text(DEMO_W / 2, 642, "1000 ns = 0.001 ms: a frame at 60 fps has 16.7 ms", DEMO_SOFT, 24, fa_center);
        if (done && demo_button(540, 676, 200, 38, "Again", false, 22))
        {
            done = false;
            round_now = 0;
            log = [];
            best = array_create(8, 1000000);
        }
    };
    static clean = function() { profiler_stop(); };
}

function DemoTestsPage() constructor
{
    title = "Self-test";
    done = false;
    log = [];
    pf_tests_start();
    static step = function(_seconds)
    {
        pf_tests_step();
        done = global.pf_state.done;
    };
    static draw = function()
    {
        var _t = global.pf_state, _n = array_length(_t.lines), _first = max(0, _n - 25);
        demo_round(24, 72, 1232, 590, DEMO_PANEL, 18);
        draw_set_font(fnt_profiler);
        for (var _i = _first; _i < _n; _i++)
        {
            var _bad = string_pos("FAILED", _t.lines[_i]) > 0, _c = _bad ? DEMO_BAD : (string_char_at(_t.lines[_i], 1) == " " ? DEMO_SOFT : DEMO_TEXT);
            draw_text_transformed_color(44, 80 + (_i - _first) * 23, string_copy(_t.lines[_i], 1, 120), 0.65, 0.65, 0, _c, _c, _c, _c, 1);
        }
        demo_text(DEMO_W / 2, 670, _t.done ? (_t.failed == 0 ? $"All {_t.passed} checks passed" : $"{_t.failed} of {_t.passed + _t.failed} checks failed") : $"{_t.part}... {_t.passed} checks passed so far", _t.failed > 0 ? DEMO_BAD : (_t.done ? DEMO_GOOD : DEMO_SOFT), 28, fa_center);
    };
    static clean = function() { __profiler_reset(); };
}

/// How this game was built
function pf_kind()
{
    if (os_browser != browser_not_a_browser) return "HTML5";
    return code_is_compiled() ? "YYC" : "VM";
}
