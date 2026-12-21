/// @desc The page, and the autotest
if (os_browser != browser_not_a_browser && (page_w != browser_width || page_h != browser_height))
{
    // as large as the page allows
    page_w = browser_width;
    page_h = browser_height;
    var _scale = min(page_w / DEMO_W, page_h / DEMO_H);
    window_set_size(floor(DEMO_W * _scale), floor(DEMO_H * _scale));
    window_center();
}
if (page != undefined) page.step(min(delta_time / 1000000, 0.1));
if (!autotest)
{
    if (page != undefined && keyboard_check_pressed(vk_escape)) open_page("menu");
    exit;
}

// the autotest: each page for a while, and a picture of it
frames++;
if (turn < 0)
{
    if (frames < 30) exit; // let the window appear
    turn = 0;
    frames = 0;
    open_page(order[0]);
    exit;
}
if (page != undefined && !page.done)
{
    frames = 0;
    exit;
}
if (frames == 10) shot = order[turn];
if (frames < (os_browser == browser_not_a_browser ? 13 : 60)) exit; // in a browser the picture is taken from outside, a little later
frames = 0;
if (page != undefined) extra = array_concat(extra, page.log);
turn++;
if (turn < array_length(order))
{
    open_page(order[turn]);
    exit;
}
var _t = global.pf_state, _all = pf_expected();
// the exact number, so that a run that leaves something out is no PASS
var _result = _t.failed == 0 && _t.passed == _all ? "PASS" : "FAIL";
var _text = $"{profiler_get_version()}, on os {os_type}, browser {os_browser}\n";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
for (var _i = 0; _i < array_length(extra); _i++) _text += extra[_i] + "\n";
_text += $"{_t.passed} passed of {_all}, {_t.failed} failed\nRESULT={_result}\n";
show_debug_message($"GPF: {_t.passed} passed of {_all}, {_t.failed} failed RESULT={_result}");
autotest = false;
if (os_browser == browser_not_a_browser)
{
    var _f = file_text_open_write("gmprofiler_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
    if (os_type == os_android) open_page("swarm"); // the emulator's script takes a picture of it
    else if (os_type != os_ios) game_end(); // an iPhone app does not end itself: the log is in the file
}
