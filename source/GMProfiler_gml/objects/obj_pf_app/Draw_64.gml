/// @desc Texts and buttons
if (page != undefined)
{
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 40, "GMProfiler", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 140, "See where the time of a GameMaker game goes", DEMO_SOFT, 28, fa_center);
var _cards = [
    ["swarm", "A small game", "The overlay, Tracy, recordings, a slow frame\nand a forgotten profiler_end"],
    ["cost", "What a zone costs", "Measured on this device:\nswitched off, and with somebody looking"],
    ["tests", "Self-test", "Every function, wrong input\nand wrong order"]];
var _go = "";
for (var _i = 0; _i < 3; _i++)
{
    var _x = 330, _y = 214 + _i * 146, _over = demo_mouse_in(_x, _y, 620, 130);
    demo_round(_x, _y, 620, 130, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 22, 8, 86, [DEMO_COOL, DEMO_HOT, DEMO_GOOD][_i], 6);
    demo_text(_x + 32, _y + 8, _cards[_i][1], c_white, 34);
    demo_text(_x + 32, _y + 54, _cards[_i][2], DEMO_SOFT, 24);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
demo_text(DEMO_W / 2, 668, $"{profiler_get_version()} with Tracy {profiler_get_tracy_version()} by Bartosz Taudul", DEMO_SOFT, 20, fa_center);
if (_go != "") open_page(_go);
