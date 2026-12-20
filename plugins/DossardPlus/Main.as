[Setting category="General" name="IsEnabled"] bool Setting_isEnabled = true;
[Setting category="General" name="Override color"] bool Setting_colorOverride = false;
[Setting category="General" name="Color" color] vec3 Setting_color(1);
[Setting category="General" name="Hide with game UI"] bool Setting_hideInterface = false;
[Setting category="Trigram" name="Text override"] bool Setting_triOverride = false;
[Setting category="Trigram" name="Text"] string Setting_triText = "ABC";
[Setting category="Trigram" name="Hide"] bool Setting_triHidden = false;
[Setting category="Number" name="Text override"] bool Setting_numOverride = false;
[Setting category="Number" name="Text"] string Setting_numText = "DE";
[Setting category="Number" name="Hide"] bool Setting_numHidden = false;
[Setting category="Opponents" name="Hide"] bool Setting_hideOpponents = false;
[Setting category="Opponents" name="Hide with game UI"] bool Setting_hideOpponentsOnInterface = false;
uint16 O_DOSSARD = Reflection::GetType("CSceneVehicleVisState").GetMember("GroundDist").Offset - 12;
bool g_break = false;
string g_dossard;
Dev::HookInfo@ g_hook;
uint64 g_ptr;
void Main() {
    g_ptr = Dev::FindPattern("f3 0f 10 52 ?? 4c 8b da f3 0f 59 15 ?? ?? ?? ?? 4c 8b d1");
    if (g_ptr == 0) throw("pattern not found");
    trace("hooking " + Text::FormatPointer(g_ptr));
    @g_hook = Dev::Hook(g_ptr, 0, "Hook");
    auto App = cast<CTrackMania>(GetApp());
    while (true) {
        yield();
        if (g_break) {
            g_break = false;
            break;
        }
        try {
            g_dossard = (App.Network.IsMultiInternet
                ? cast<CSmScriptPlayer>(cast<CSmPlayer>(
                    App.CurrentPlayground.GameTerminals[0].ControlledPlayer
                ).ScriptAPI).Dossard_Number
                : ""
            ) + App.CurrentProfile.User_Trigram;
        } catch { }
    }
}
void OnDestroyed() {
    if (g_hook !is null) {
        trace("unhooking " + Text::FormatPointer(g_ptr));
        Dev::Unhook(g_hook);
    }
    g_break = true;
}
void OnDisabled() {
    OnDestroyed();
}
void OnEnabled() {
    startnew(Main);
}
void Hook(uint64 rdx) {
    rdx += O_DOSSARD;
    auto App = cast<CTrackMania>(GetApp());
    if (!Setting_isEnabled || App.CurrentPlayground is null) return;
    if (g_dossard != (App.Network.IsMultiInternet ? Dev::ReadCString(rdx, 5) : Dev::ReadCString(rdx + 2, 3))) {
        if (Setting_hideOpponents || Setting_hideOpponentsOnInterface && !UI::IsGameUIVisible()) Dev::WriteCString(rdx, "     ");
        return;
    }
    Write(rdx + 2, 3, Setting_triHidden, Setting_triOverride, Setting_triText);
    Write(rdx, 2, Setting_numHidden, Setting_numOverride, Setting_numText);
    if (Setting_colorOverride) {
        Dev::Write(rdx + 8, uint8(Setting_color.x * 255));
        Dev::Write(rdx + 9, uint8(Setting_color.y * 255));
        Dev::Write(rdx + 10, uint8(Setting_color.z * 255));
    }
}
void Write(uint64 ptr, int len, bool hide, bool custom, string _text) {
    if (hide || Setting_hideInterface && !UI::IsGameUIVisible()) Dev::WriteCString(ptr, Text::Repeat(" ", len));
    else if (custom) Dev::WriteCString(ptr, (_text + Text::Repeat(" ", Math::Max(0, len - _text.Length))).SubStr(0, len));
}
