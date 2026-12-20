typedef bool b;
[Setting name="Enabled"] b Setting_isEnabled = true;
[Setting name="Hide with game UI"] b Setting_hideInterface = false;
[Setting name="Override color"] b Setting_colorOverride=false;
[Setting name="Color" color] vec3 Setting_color(1);
[Setting name="Override trigram"] b Setting_triOverride = false;
[Setting name="Trigram text"] string Setting_triText = "ABC";
[Setting name="Hide trigram"] b Setting_triHidden = false;
[Setting name="Override number"] b Setting_numOverride = false;
[Setting name="Number text"] string Setting_numText = "DE";
[Setting name="Hide number"] b Setting_numHidden = false;
[Setting name="Hide on other cars"] b Setting_hideOpponents = false;
[Setting name="Hide on other cars with game UI"] b Setting_hideOpponentsOnInterface = false;
uint16 O_DOSSARD = Reflection::GetType("CSceneVehicleVisState").GetMember("GroundDist").Offset - 12;
Dev::HookInfo@ g_hook;
string g_myDossard;
void Main() {
    auto ptr = Dev::FindPattern("f3 0f 10 52 ?? 4c 8b da f3 0f 59 15 ?? ?? ?? ?? 4c 8b d1");
    if (ptr == 0) throw("");
    @g_hook = Dev::Hook(ptr, 0, "Hook");
    auto App = cast<CTrackMania>(GetApp());
    while (true) {
        yield();
        try {
            g_myDossard = (App.Network.IsMultiInternet
                ? cast<CSmScriptPlayer>(cast<CSmPlayer>(
                    App.CurrentPlayground.GameTerminals[0].ControlledPlayer
                ).ScriptAPI).Dossard_Number
                : ""
            ) + App.CurrentProfile.User_Trigram;
        } catch { }
    }
}
void OnDestroyed() {
    if (g_hook !is null) Dev::Unhook(g_hook);
}
void Hook(uint64 rdx) {
    rdx += O_DOSSARD;
    auto App = cast<CTrackMania>(GetApp());
    if (!Setting_isEnabled || App.CurrentPlayground is null) return;
    if (g_myDossard != (App.Network.IsMultiInternet ? Dev::ReadCString(rdx, 5) : Dev::ReadCString(rdx + 2, 3))) {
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
void Write(uint64 ptr, int len, b hide, b custom, string _text) {
    if (hide || Setting_hideInterface && !UI::IsGameUIVisible()) Dev::WriteCString(ptr, Text::Repeat(" ", len));
    else if (custom) Dev::WriteCString(ptr, (_text + Text::Repeat(" ", Math::Max(0, len - _text.Length))).SubStr(0, len));
}
