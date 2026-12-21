/// The demo's controller: the menu, one page at a time, and the autotest
page = undefined;
page_w = 0;
page_h = 0;
depth = -15500; // its pictures are taken after the overlay is drawn
draw_set_circle_precision(16);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMPROFILER_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every
// page, then the log file, and the game ends. On the page "swarm" it waits a while for Tracy: tools/*/ run tracy-capture then
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMPROFILER_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = ["tests", "swarm", "cost", "menu"];
turn = -1;
frames = 0;
shot = "";
extra = []; // lines of the log that are no checks

open_page = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "swarm": page = new DemoSwarmPage(autotest); break;
        case "cost": page = new DemoCostPage(autotest ? 10 : 30); break;
        case "tests": page = new DemoTestsPage(); break;
    }
};

if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GPF: exception {_e.longMessage} {_e}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmprofiler_autotest_log.txt");
        if (variable_global_exists("pf_state")) for (var _i = 0; _i < array_length(global.pf_state.lines); _i++) file_text_write_string(_f, global.pf_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
