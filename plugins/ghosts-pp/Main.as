const string   CACHE_FAVORITES_FILE          = IO::FromStorageFolder("favorite_players.jsons");
const string   CACHE_LOGINS_FILE             = IO::FromStorageFolder("player_names.jsons");
const string   configUrl                     = "https://openplanet.dev/plugin/ghosts-pp/config/version-compat";
const string   GHOSTS_DIR                    = IO::FromStorageFolder("ghosts/");
const uint16   GhostInstIdsOffset            = GetOffset("NGameGhostClips_SMgr", "Ghosts") + 0x10;
const string   HTTP_BASE_URL                 = "http://127.0.0.1:" + 29907 + "/";
const string   INDEX_GHOSTS_FILE             = IO::FromStorageFolder("ghost_index.jsons");
const string[] KnownSafeVersions             = { "2024-07-02_14_35", "2024-08-08_14_58", "2024-08-30_17_09", "2024-09-17_11_17", "2024-10-04_11_08", "2024-12-04_12_20", "2024-12-12_15_15", "2025-07-04_14_15", "2025-12-17_20_05", "2025-12-19_19_41", "2026-02-02_17_51", "2026-07-22_18_27", "2026-12-01_21_31" };
const uint16   O_APP_CURR_PG                 = GetOffset("CTrackMania", "CurrentPlayground");
const uint16   O_APP_GAMECAM                 = GetOffset("CGameCtnApp", "GameScene") + 0x10;
const uint16   O_CSMARENARULES_MAXGHOSTALPHA = GetOffset("CSmArenaRules", "RulesStateEndTime") + 0x8;
const uint16   O_GAMECTNAPP_BACKTOMENUCALLED = GetOffset("CGameCtnApp", "Editor") - (0x7D8 - 0x7B4);
const string   PluginName                    = Meta::ExecutingPlugin().Name;
const int      TABLE_FLAGS                   = UI::TableFlags::SizingStretchProp | UI::TableFlags::RowBg;
[Setting category="Scrubber Size / Pos" name="Show when UI off"]                                                                                                                                      bool               S_ScrubberWhenUIOff               = true;
[Setting category="Scrubber Size / Pos" name="Show when Overlay off"]                                                                                                                                 bool               S_ScrubberWhenOverlayOff          = true;
[Setting category="Scrubber Size / Pos" name="Center Scrubber (X axis; \\$f80Overrides X Position\\$z)"]                                                                                              bool               S_ScrubberCenterX                 = true;
[Setting category="Scrubber Size / Pos" name="X position (relative to screen)" min=0 max=1]                                                                                                           float              S_XPosRel                         = 0.25;
[Setting category="Scrubber Size / Pos" name="Y position (relative to screen)" min=0 max=1]                                                                                                           float              S_YPosRel                         = 0.94;
[Setting category="Scrubber Size / Pos" name="Width (relative to screen)" min=0 max=1]                                                                                                                float              S_XWidth                          = 0.65;
[Setting category="Scrubber Size / Pos" name="Background Alpha" min=0 max=1]                                                                                                                          float              S_ScrubberBgAlpha                 = 1.0;
[Setting category="Scrubber Size / Pos" name="Text Color" color]                                                                                                                                      vec4               S_TextColor                       = vec4(1);
[Setting category="Scrubber Size / Pos" name="Font Size"]                                                                                                                                             Font               S_FontSize                        = Font::Large;
[Setting category="Scrubber Size / Pos" name="Show the advanced tools above the scrubber"]                                                                                                            bool               S_ForceShowAdvOnTop               = false;
[Setting category="Scrubber Size / Pos" name="Always show advanced tools"]                                                                                                                            bool               S_AlwaysShowAdv                   = false;
[Setting category="Scrubber Size / Pos" name="After hover hide delay" min=0 max=10000 description="When driving, the scrubber will auto-disappear after this many miliseconds."]                      uint               S_HoverHideDelay                  = 2500;
[Setting category="Scrubber Size / Pos" name="Never hide the scrubber" description="Overrides hover hide delay"]                                                                                      bool               S_NeverHideScrubber               = false;
[Setting category="Camera" name="Force Ghost Camera"]                                                                                                                                                 ScrubberSpecCamera S_SpecCamera                      = ScrubberSpecCamera::None;
[Setting category="General" name="Log Level"]                                                                                                                                                         LogLevel           S_LogLevel                        = LogLevel::Info;
[Setting category="General" name="Show scrubber during race countdown?"]                                                                                                                              bool               S_ShowScrubberBeforeStart         = true;
[Setting category="General" name="Show Ghost Save Notifications?"]                                                                                                                                    bool               S_ShowSaveNotifications           = true;
[Setting category="General" name="Enable in Editor"]                                                                                                                                                  bool               S_EnableInEditor                  = false;
[Setting category="General" name="Draw Letterbox Bars (hides glitched gfx)"]                                                                                                                          bool               S_DrawLetterboxBars               = false;
[Setting category="General" name="Mute / Soften Engine Sounds when Scrubbing"]                                                                                                                        bool               S_SoftenEngineSounds              = true;
[Setting category="General" name="Volume DB: Engine Sounds when Scrubbing" min=-60 max=0]                                                                                                             float              S_EngineSoundsDB                  = -20.;
[Setting category="General" name="Suppress unlock timeline prompt"]                                                                                                                                   bool               S_SuppressUnlockTimelinePrompt    = false;
[Setting category="General" name="Autoload favorited players?" description="Automatically load ghosts from favorited players when entering a map"]                                                    bool               S_AutoloadFavoritedPlayers        = false;
[Setting category="General" name="Number to autoload?" description="Will limit the number of automatically loaded ghosts from favorited players. More ghosts = more lag loading a map." min=0 max=20] uint               S_AutoloadFavoritedPlayersNb      = 6;
[Setting category="General" name="Scrubber Easing: Enable (\\$<\\$4f4New!\\$>)"]                                                                                                                      bool               S_ApplyScrubEasing                = true;
[Setting category="General" name="Scrubber Easing: Strength (default: 10) (\\$<\\$4f4New!\\$>)" min=1 max=25 drag]                                                                                    float              S_ScrubEasingDecay                = 10.0f;
[Setting category="Ghost Inputs" name="Show Inputs while Spectating Ghosts?"]                                                                                                                         bool               S_ShowInputsWhileSpectatingGhosts = true;
[Setting category="Ghost Inputs" name="Show Ghost Inputs when UI is hidden?"]                                                                                                                         bool               S_ShowInputsWhenUIHidden          = false;
[Setting category="Ghost Inputs" name="Show Steering %?"]                                                                                                                                             bool               S_ShowSteeringPct                 = true;
[Setting category="Ghost Inputs" name="Hide Ghost Inputs when only 1 ghost is loaded?" description="Because Dashboard already shows it in this case."]                                                bool               S_HideInputsIfOnlyGhost           = true;
[Setting category="Ghost Inputs" name="Height (relative to screen)" min=0 max=1 drag]                                                                                                                 float              S_InputsHeight                    = 0.147;
[Setting category="Ghost Inputs" name="Position X (relative to screen)" min=0 max=1 drag]                                                                                                             float              S_InputsPosX                      = 0.5;
[Setting category="Ghost Inputs" name="Position Y (relative to screen)" min=0 max=1 drag]                                                                                                             float              S_InputsPosY                      = 0.03;
[Setting category="Ghost Inputs" name="Shape"]                                                                                                                                                        KeyboardShape      Setting_Keyboard_Shape            = KeyboardShape::Rectangle;
[Setting category="Ghost Inputs" name="Empty fill color" color]                                                                                                                                       vec4               Setting_Keyboard_EmptyFillColor   = vec4(0, 0, 0, 0.7f);
[Setting category="Ghost Inputs" name="Fill color" color]                                                                                                                                             vec4               Setting_Keyboard_FillColor        = vec4(1, 0.2f, 0.6f, 1);
[Setting category="Ghost Inputs" name="Border color" color]                                                                                                                                           vec4               Setting_Keyboard_BorderColor      = vec4(1, 1, 1, 1);
[Setting category="Ghost Inputs" name="Border width" drag min=0 max=10]                                                                                                                               float              Setting_Keyboard_BorderWidth      = 1.0f;
[Setting category="Ghost Inputs" name="Border radius" drag min=0 max=50]                                                                                                                              float              Setting_Keyboard_BorderRadius     = 2.0f;
[Setting category="Ghost Inputs" name="Spacing" drag min=0 max=100]                                                                                                                                   float              Setting_Keyboard_Spacing          = 10.0f;
[Setting category="Ghost Inputs" name="Inactive alpha" drag min=0 max=1]                                                                                                                              float              Setting_Keyboard_InactiveAlpha    = 0.4f;
[Setting category="Ghost Opacity" name="Solo: Set Ghost Opacity?"]                                                                                                                                    bool               S_SetGhostAlphaTo1                = false;
[Setting category="Ghost Opacity" name="Online: Set Ghost Opacity?"]                                                                                                                                  bool               S_GhostOpacityOverrideOnline      = false;
[Setting category="Ghost Opacity" name="Ghost Opacity Override (TimeAttack)" min=0 max=1 drag]                                                                                                        float              S_GhostOpacityTimeAttack          = 0.9;
[Setting category="Ghost Opacity" name="Ghost Opacity Override (Solo)" min=0 max=1 drag]                                                                                                              float              S_GhostOpacitySolo                = 0.9;
[Setting category="GPS Scrubber" name="Enable scrubber when watching GPS?"]                                                                                                                           bool               S_EnableGPSScrubbing              = true;
[Setting hidden]                                                                                                                                                                                      string             S_SavedOkayGameVersion            = "";
[Setting hidden]                                                                                                                                                                                      bool               S_ShowWindow                      = true;
[Setting hidden]                                                                                                                                                                                      bool               S_UseGhostLayer                   = true;
HttpResponse             _404_Response                          = HttpResponse(404, "Not found");
CGameCtnMediaClip@       _activeClip;
float                    _activeClipDuration;
float                    _clipTimeToSet                         = 0;
bool                     _hasClipTimeToSet                      = false;
bool                     _lastActiveClipWasGPS;
uint                     _lastMapAuthorTime                     = 0;
bool                     _lastMapHasGPSCheck                    = false;
uint                     _lastMapMwIdVal                        = 0;
float                    _lastScrub_max                         = 0;
float                    _lastScrub_t                           = 0;
bool                     _MASAAU_Running                        = false;
int16                    _o_gcp_consts_off                      = 0;
uint                     allowSetStartTimeNow_BeforeEq          = 0;
float                    defaultSpecialBoostVolume              = -999.9;
float                    defaultWheelSurfVolume                 = -999.9;
bool                     EngineSounds_applied;
dictionary               Favorites;
Json::Value@[]           FavoritesArr;
vec2                     fp;
bool                     g_BlockAllGhostsSetTimeNow             = true;
bool                     g_BlockNextClearForcedTarget;
bool                     g_BlockNextGhostsSetTimeAny;
bool                     g_BlockNextSpawnPlayer;
DebugCacheTab            g_DebugCacheTab;
DebugClipsTab            g_DebugClips;
DebugLaunchedPbGhostTab  g_DebugLaunchedPbGhostTab;
DebugGhostsTab           g_DebugTab;
float                    g_DT                                   = 20;
float                    g_DT_sec                               = 0.02;
FavoritesTab             g_Favorites;
UI::Font@                g_fontBold;
UI::Font@                g_fontLarge;
UI::Font@                g_fontLarger;
UI::Font@                g_fontMono;
UI::Font@                g_fontStd;
GhostFinder@             g_GhostFinder;
bool                     g_Initialized                          = false;
LeaderboardTab           g_LeaderboardTab;
LoadGhostsTab            g_LoadGhostTab;
MedalsTab                g_Medals;
int                      g_NvgFont                              = nvg::LoadFont("DroidSans.ttf");
int                      g_NvgFontBold                          = nvg::LoadFont("DroidSans-bold.ttf");
PlayersTab               g_Players;
SavedTab                 g_Saved;
SaveGhostsTab            g_SaveGhostTab;
ScrubberDebugTab         g_ScrubDebug;
bool                     g_ShowUnlockTimerPrompt                = false;
UrlTab                   g_UrlTab;
bool                     GameVersionSafe                        = false;
uint16                   GhostClipsMgrOffset                    = 0;
dictionary               Ghosts;
Json::Value@[]           GhostsArr;
dictionary               ghostWsidsLoaded;
dictionary               ghostWsidsLoading;
bool                     hasDoneInit                            = false;
FunctionHookHelperAsync@ Hook_CameraUpdatePos                   = FunctionHookHelperAsync("E8 ?? ?? ?? ?? 8B F0 85 C0 74 ?? 8B 43 08", 0x0, 0, "_OnCameraUpdatePos", Dev::PushRegisters::Basic, true);
FunctionHookHelper@      Hook_UpdateMediatrackerClipCurrentTime = FunctionHookHelper("F3 0F ?? ?? F3 0F ?? ?? E8 ?? ?? ?? ?? 0F 2F", 8, 0, "After_UpdateMTClipCurrTime", Dev::PushRegisters::SSE, true);
float                    inputs_padding                         = -1;
bool                     isLoading                              = false;
bool                     isLoadingGhosts                        = false;
MemPatcher               kinematicsControlPatch                 = MemPatcher("89 91 04 0D 00 00 8B 05 ?? ?? ?? ?? 48 89 7C 24 28 4C 89 7C 24 20 85 C0 74 2D 8B FD 8B F0", { 0 }, { "90 90 90 90 90 90" });
bool                     KnownSafe                              = false;
uint                     lastBlockedSetStartTimeNow             = 1;
float                    lastClipLength                         = 1.0;
uint                     lastDraw_StartTime                     = 0;
vec2                     lastFov;
int                      lastGhostsStartOrSpawnTime;
uint                     lastHover;
uint                     lastLoadedGhostRaceTime                = 0;
iso4                     lastLoc;
nat3                     lastRenderLoadingCounts;
uint                     lastRenderLoadingInProg                = 0;
uint                     lastSetEngineSounds                    = 0;
uint                     lastSetForcedCamera                    = 1;
uint                     lastSetGhostOffset                     = 0;
int                      lastSetStartTime                       = 5000;
uint                     lastSpawnTime;
MwId                     lastSpectatedGhostInstanceId           = MwId(uint(-1));
uint                     lastSpectatedGhostRaceTime             = 0;
uint                     lastTaCheck                            = 0;
bool                     lastTaCheckResult                      = false;
int                      LoadingGhosts_Loading                  = 0;
int                      LoadingGhosts_NbDone                   = 0;
int                      LoadingGhosts_NbError                  = 0;
int                      LoadingGhosts_NbTotal                  = 0;
AnimMgr@                 lbAnimMgr;
dictionary               LoginNames;
dictionary               Logins;
Json::Value@[]           LoginsArr;
dictionary               Maps;
Json::Value@[]           MapsArr;
double                   maxTime                                = 0.;
MemPatcher               MP_Set338Pattern1                      = MemPatcher("03 00 00 F3 0F 11 91 ?? 03 00 00 76", { 3 }, { "90 90 90 90 90 90 90 90" });
MemPatcher               MP_Set338Pattern2                      = MemPatcher("CD CC 4C 3E F3 0F 11 89 ?? 03 00 00 C3", { 4 }, { "90 90 90 90 90 90 90 90" });
vec2                     pendingScroll;
bool                     permissionsOkay                        = false;
vec2                     pos;
bool                     requestEnded                           = true;
bool                     requestStarted                         = true;
ResetHook                resetHook;
uint                     retries                                = 0;
bool                     S_AutoUnlockTimelineSolo               = false;
string                   s_currMap;
vec2                     screen;
vec2                     screenScaled;
ScrubberMgr              scrubberMgr;
HttpServer@              server;
int                      setGhostStartTimeNextFrame             = 0;
string                   setVolumeOrigBytes;
uint64                   setVolumePtr;
bool                     showAdvanced                           = false;
vec2                     size;
vec2                     spacing;
SpectateHook             spectateHook;
const Tab@[]@            tabs                                   = { PBTab(), NearTime(), AroundRank(), Intervals(), @g_Favorites, @g_LoadGhostTab, @g_SaveGhostTab, @g_Saved, @g_Players, @g_Medals, @g_DebugTab, @g_DebugClips, @g_ScrubDebug, @g_UrlTab, @g_LeaderboardTab };
ClearTask@[]             tasksToClear;
string                   TmGameVersion;
ToggleHook               toggleHook;
UnapplyHookFn@[]         unapplyHookFns;
dictionary               warnTracker;
float                    ySize;
int16 get_O_GCP_CONSTS_OFF() {
    if (_o_gcp_consts_off == 0) {
        _o_gcp_consts_off = int16(GetOffset("CGameCtnMediaClipPlayer", "EdMediaTracks")) - 0x58;
        if (TmGameVersion.Length == 0) TmGameVersion = GetApp().SystemPlatform.ExeVersion;
        warn("Adjusting GCP consts offset for version since >= 24-6-20: " + TmGameVersion + "; new offset: " + _o_gcp_consts_off);
        warn("O_GHOSTCLIPPLAYER_CURR_TIME: " + Text::Format("0x%04x", O_GHOSTCLIPPLAYER_CURR_TIME));
    }
    return _o_gcp_consts_off;
}
uint16 get_O_GHOSTCLIPPLAYER_CURR_TIME()        { return 0x1A4 + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_DO_MOTION_INTERP() { return 0x30C + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_TOTAL_TIME()       { return 0x320 + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_TIME_SPEED_3()     { return 0x324 + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_DO_DELTA_ADVANCE() { return 0x330 + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_FRAME_DELTA()      { return 0x2F8 + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_TIME_SPEED_1()     { return 0x1A8 + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_TIME_SPEED_2()     { return 0x300 + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_START_TIME()       { return 0x308 + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_IS_PLAYING()       { return 0x30C + O_GCP_CONSTS_OFF; }
uint16 get_O_GHOSTCLIPPLAYER_CURR_TIME3()       { return 0x328 + O_GCP_CONSTS_OFF; }
funcdef bool UnapplyHookFn();
enum EStart {
    NotStarted,
    Character,
    Vehicle,
    VehicleMix
}
enum Font {
    Std = 0,
    Bold = 1,
    Large = 2,
    Larger = 3,
    Mono = 4
}
enum GhostInputsSource {
    ClipManager,
    DevDataFileMgr
}
enum LogLevel {
    Error,
    Warning,
    Info,
    Trace,
    Debug
}
enum KeyboardShape {
    Rectangle,
    Ellipse,
    Compact
}
enum PlaybackSpeeds {
    x4 = 0,
    x2,
    x1,
    x0_7,
    x0_5,
    x0_3,
    x0_1,
    x0_01,
    nx0_01,
    nx0_1,
    nx0_5,
    nx1,
    nx2,
    nx4,
    LAST
}
enum ScrubberMode {
    Playback,
    Paused,
    CustomSpeed,
}
enum ScrubberSpecCamera {
    None = 0x0,
    Cam1 = 0x12,
    Cam2 = 0x13,
    Cam3 = 0x14,
    BW   = 0x15
}
enum ServerState {
    NotStarted,
    Running,
    Shutdown,
    Error
}
class AnimMgr {
    float animDuration;
    float animOut           = 0.0;
    bool  lastGrowing       = false;
    uint  lastGrowingChange = 0;
    uint  lastGrowingCheck  = 0;
    float t                 = 0.0;
    AnimMgr(bool startOpen = false, float duration = 250.0) {
        t = startOpen ? 1.0 : 0.0;
        animOut = t;
        animDuration = duration;
    }
    bool Update(bool growing, float clampMax = 1.0) {
        if (lastGrowingChange == 0) lastGrowingChange = Time::Now;
        if (lastGrowingCheck == 0) lastGrowingCheck = Time::Now;
        lastGrowingCheck = Time::Now;
        t = Math::Clamp(t + (growing ? 1.0 : -1.0) * Math::Min(float(int(Time::Now) - int(lastGrowingCheck)) / animDuration, 0.2), 0.0, 1.0);
        if (lastGrowing != growing) {
            lastGrowing = growing;
            lastGrowingChange = Time::Now;
        }
        animOut = Math::Min(clampMax, -(t * (t - 2.)));
        return animOut > 0.;
    }
}
class AroundRank : Tab {
    AroundRank() {
        super("Rank");
    }
    void DrawInner() override {
        UI::Text(Name + "...");
    }
}
class ClearTask {
    CMwNod@                 nod;
    bool                    released = false;
    CWebServicesTaskResult@ task;
    CGameUserManagerScript@ get_userMgr() {
        return cast<CGameUserManagerScript>(nod);
    }
    CGameDataFileManagerScript@ get_dataFileMgr() {
        return cast<CGameDataFileManagerScript>(nod);
    }
    CGameScoreAndLeaderBoardManagerScript@ get_scoreMgr() {
        return cast<CGameScoreAndLeaderBoardManagerScript>(nod);
    }
    ClearTask(CWebServicesTaskResult@ task, CMwNod@ owner) {
        @this.task = task;
        @nod = owner;
    }
    void Release() {
        if (released) return;
        released = true;
        if (userMgr !is null) userMgr.TaskResult_Release(task.Id);
        else if (dataFileMgr !is null) dataFileMgr.TaskResult_Release(task.Id);
        else if (scoreMgr !is null) scoreMgr.TaskResult_Release(task.Id);
        else warn("ClearTask.Release called but I don't know how to handle this type: " + Reflection::TypeOf(nod).Name);
    }
}
class DebugCacheTab : Tab {
    DebugCacheTab() {
        super("[D] Cache");
    }
    void DrawInner() override {
        UI::Columns(2);
        DrawValLabel(isLoading, "isLoading");
        DrawValLabel(hasDoneInit, "hasDoneInit");
        DrawValLabel(hasDoneInit && !isLoading, "IsInitialized");
        DrawValLabel(GhostsArr.Length, "GhostsArr.Length");
        DrawValLabel(LoginsArr.Length, "LoginsArr.Length");
        DrawValLabel(FavoritesArr.Length, "FavoritesArr.Length");
        DrawValLabel(MapsArr.Length, "MapsArr.Length");
        UI::Separator();
        DrawValLabel(lastSetStartTime, "lastSetStartTime");
        DrawValLabel(lastSpectatedGhostInstanceId.Value, "lastSpectatedGhostInstanceId.Value");
        DrawValLabel(lastSpectatedGhostRaceTime, "lastSpectatedGhostRaceTime");
        UI::Columns(1);
    }
}
class DebugClipsTab : Tab {
    DebugClipsTab() {
        super("[D] Clips");
    }
    void DrawClip(const string&in name, CGameCtnMediaClipPlayer@ clip, uint64 ptr, string[]@ debugVals) {
        UI::Text(name);
        UI::Indent();
        CopiableLabel("ptr: " + Text::FormatPointer(ptr), Text::FormatPointer(ptr));
        UI::Text("Debug vals: " + Text::Join(debugVals, ", "));
        if (UI::Button("Pause " + name)) SetGhostClipPlayerPaused(clip, 3.0);
        if (UI::Button("Unpause " + name)) SetGhostClipPlayerUnpaused(clip, 3.0, float(GetMaxGhostDuration(GetApp())) / 1000.);
        UI::Unindent();
    }
    void DrawInner() override {
        auto mgr = Get(GetApp());
        if (mgr is null) return;
        auto clip1 = GetMainClipPlayer(mgr);
        auto clip2 = GetPBClipPlayer(mgr);
        DrawClip("clip1", clip1, Dev::GetOffsetUint64(mgr, 0x30), GetGhostClipPlayerDebugValues(clip1));
        UI::Separator();
        DrawClip("clip2 (PB clip)", clip2, Dev::GetOffsetUint64(mgr, 0x50), GetGhostClipPlayerDebugValues(clip2));
        if (clip2 !is null && clip2.Clip !is null) UI::Text("Tracks: " + clip2.Clip.Tracks.Length);
        if (clip2 !is null && UI::Button("Explore PB Clip")) ExploreNod("PB Clip", clip2);
    }
}
class DebugGhostsTab : Tab {
    DebugGhostsTab() {
        super("[D] Ghosts");
    }
    void DrawInner() override {
        auto mgr = Get(GetApp());
        if (mgr !is null) for (uint i = 0; i < mgr.Ghosts.Length; i++) DrawDebugGhost(mgr.Ghosts[i], i);
    }
    void DrawDebugGhost(NGameGhostClips_SClipPlayerGhost@ gc, uint i) {
        auto zcc = gc.GhostZoneCountryCache;
        if (UI::TreeNode(gc.GhostModel.GhostNickname + "( " + Time::Format(gc.GhostModel.RaceTime) + " )" + "##" + i, UI::TreeNodeFlags::None)) {
            if (zcc is null) UI::Text("GhostZoneCountryCache is null");
            else if (UI::TreeNode("GhostZoneCountryCache##" + i, UI::TreeNodeFlags::DefaultOpen)) {
                UI::Columns(2);
                DrawValLabel(zcc.Description, "Description");
                DrawValLabel(zcc.IdName, "IdName");
                DrawValLabel(tostring(zcc.IsGroup), "IsGroup");
                DrawValLabel(zcc.Name, "Name");
                DrawValLabel(zcc.Login, "Login");
                DrawValLabel(zcc.Path, "Path");
                UI::Columns(1);
                UI::TreePop();
            }
            if (UI::TreeNode("CGameCtnMediaClip##" + i, UI::TreeNodeFlags::DefaultOpen)) {
                UI::Columns(2);
                DrawValLabel(gc.Clip.LocalPlayerClipEntIndex, "LocalPlayerClipEntIndex");
                DrawValLabel(gc.Clip.Compat_IntroRelativeToBlock, "Compat_IntroRelativeToBlock");
                DrawValLabel(gc.Clip.IdName, "IdName");
                DrawValLabel(gc.Clip.Name, "Name");
                DrawValLabel(gc.Clip.StopOnRespawn, "StopOnRespawn");
                DrawValLabel(gc.Clip.StopWhenLeave, "StopWhenLeave");
                DrawValLabel(gc.Clip.StopWhenRespawn, "StopWhenRespawn");
                DrawValLabel(gc.Clip.TriggersBeforeRaceStart, "TriggersBeforeRaceStart");
                DrawValLabel(gc.Clip.Tracks.Length, "Tracks.Length");
                UI::Columns(1);
                if (UI::Button("Explore Clip##" + i)) ExploreNod("Clip", gc.Clip);
                UI::TreePop();
            }
            if (UI::TreeNode("Model##" + i, UI::TreeNodeFlags::DefaultOpen)) {
                UI::Columns(2);
                CopiableLabel("ptr", Text::FormatPointer(Dev::GetOffsetUint64(gc, GetOffset("NGameGhostClips_SClipPlayerGhost", "GhostModel"))), true);
                DrawValLabel(gc.GhostModel.Size, "Size");
                DrawValLabel(gc.GhostModel.Duration, "Duration");
                DrawValLabel(gc.GhostModel.RaceTime, "RaceTime");
                DrawValLabel(gc.GhostModel.NbRespawns, "NbRespawns");
                DrawValLabel(gc.GhostModel.StuntsScore, "StuntsScore");
                DrawValLabel(gc.GhostModel.ModelIdentAuthor.GetName(), "ModelIdentAuthor");
                DrawValLabel(gc.GhostModel.ModelIdentName.GetName(), "ModelIdentName");
                DrawValLabel(gc.GhostModel.GhostAvatarName, "GhostAvatarName");
                DrawValLabel(gc.GhostModel.GhostCountryPath, "GhostCountryPath");
                DrawValLabel(gc.GhostModel.GhostLogin, "GhostLogin");
                DrawValLabel(gc.GhostModel.GhostNickname, "GhostNickname");
                DrawValLabel(gc.GhostModel.GhostTrigram, "GhostTrigram");
                DrawValLabel(gc.GhostModel.LightTrailColor.ToString(), "LightTrailColor");
                DrawValLabel(tostring(gc.GhostModel.m_GhostNameLogoType), "m_GhostNameLogoType");
                DrawValLabel(gc.GhostModel.Validate_ChallengeUid.GetName(), "Validate_ChallengeUid");
                DrawValLabel(gc.GhostModel.Validate_CpuKind, "Validate_CpuKind");
                DrawValLabel(gc.GhostModel.Validate_ExeChecksum, "Validate_ExeChecksum");
                DrawValLabel(gc.GhostModel.Validate_ExeVersion, "Validate_ExeVersion");
                DrawValLabel(gc.GhostModel.Validate_ExtraTool_Info, "Validate_ExtraTool_Info");
                DrawValLabel(gc.GhostModel.Validate_GameMode, "Validate_GameMode");
                DrawValLabel(gc.GhostModel.Validate_GameModeCustomData, "Validate_GameModeCustomData");
                DrawValLabel(gc.GhostModel.Validate_OsKind, "Validate_OsKind");
                DrawValLabel(gc.GhostModel.Validate_ScopeId, "Validate_ScopeId");
                DrawValLabel(gc.GhostModel.Validate_ScopeType, "Validate_ScopeType");
                DrawValLabel(gc.GhostModel.Validate_TitleId, "Validate_TitleId");
                UI::Columns(1);
                if (UI::Button("Explore Ghost##" + i)) ExploreNod("Ghost " + i, gc.GhostModel);
                UI::TreePop();
            }
            UI::TreePop();
        }
    }
}
class DebugLaunchedPbGhostTab : Tab {
    DebugLaunchedPbGhostTab() {
        super("[D] PB Ghost");
    }
    void DrawInner() override {
        auto mgr = Get(GetApp());
        if (mgr is null) UI::Text(Icons::ExclamationTriangle + " GhostClipsMgr is null");
        UI::Columns(2);
        DrawValLabel(Ghosts_PP::GetLaunchedCpGhostIx(mgr), "PB Ghost Index");
        DrawValLabel(Text::Format("%08x", uint(Ghosts_PP::GetLaunchedCpGhostInstanceId(mgr))), "PB Ghost InstanceId");
        DrawValLabel(Ghosts_PP::GetLaunchedCpGhost(mgr) !is null, "PB Ghost not null");
        UI::Columns(1);
    }
}
class DGameCtnGhost : RawBufferElem {
    DGameCtnGhost(CGameCtnGhost@ nod) {
        if (nod is null) throw("not a CGameCtnGhost");
        super(Dev::ForceCast<uint64>(nod).Get(), 0x330);
    }
    DGameCtnGhost_CPs@ get_Checkpoints() {
        return DGameCtnGhost_CPs(this.GetBuffer(GetOffset("CGameCtnGhost", "NbRespawns") + 0x8, 0x8));
    }
    DGameCtnGhost_PlayerInputs@ get_Inputs() {
        return DGameCtnGhost_PlayerInputs(this.GetBuffer(GetOffset("CGameCtnGhost", "Validate_GameModeCustomData") + (0x1A0 - 0x188), 0x18));
    }
}
class DGameCtnGhost_CP : RawBufferElem {
    DGameCtnGhost_CP(RawBufferElem@ el) {
        if (el.size != 0x8) throw("invalid size for DGameCtnGhost_CP");
        super(el.ptr, el.size);
    }
    int get_cpIndex() {
        return (this.GetInt32(0x0));
    }
    int get_cpTime() {
        return (this.GetInt32(0x4));
    }
}
class DGameCtnGhost_CPs : RawBuffer {
    DGameCtnGhost_CPs(RawBuffer@ buf) {
        super(buf.ptr, buf.size, buf.structBehindPtr);
    }
    DGameCtnGhost_CP@ GetCP(uint i) {
        return DGameCtnGhost_CP(this[i]);
    }
}
class DGameCtnGhost_PlayerInput : RawBufferElem {
    DGameCtnGhost_PlayerInput(RawBufferElem@ el) {
        if (el.size != 0x18) throw("invalid size for DGameCtnGhost_PlayerInput");
        super(el.ptr, el.size);
    }
    int get_ticks() {
        return (this.GetInt32(0xC));
    }
}
class DGameCtnGhost_PlayerInputs : RawBuffer {
    DGameCtnGhost_PlayerInputs(RawBuffer@ buf) {
        super(buf.ptr, buf.size, buf.structBehindPtr);
    }
    DGameCtnGhost_PlayerInput@ GetPlayerInput(uint i) {
        return DGameCtnGhost_PlayerInput(this[i]);
    }
}
class DGameCtnGhost_PlayerInputData : RawBufferElem {
    uint get_BytesLen() {
        return (this.GetUint32(0x20));
    }
    uint64 get_BytesPtr() {
        return (this.GetUint64(0x18));
    }
    DGameCtnGhost_PlayerInputData(uint64 ptr) {
        super(ptr, 0x30);
    }
}
class FavoritesTab : PlayersTab {
    FavoritesTab() {
        super();
        Name = "Favs";
        startnew(CoroutineFunc(this.InitSoon));
    }
    void AutoloadFavoritePlayers() {
        if (GetApp().RootMap is null) return;
        sleep(200);
        if (GetApp().RootMap is null || GetApp().PlaygroundScript is null) return;
        while (GetApp().Network.ClientManiaAppPlayground is null || GetApp().Network.ClientManiaAppPlayground.UILayers.Length < 10) yield();
        if (GetApp().RootMap is null) return;
        Json::Value@[] @favs = {};
        GetFavoritesFromNameFilter("", favs);
        uint nbToLoad = Math::Min(favs.Length, S_AutoloadFavoritedPlayersNb);
        for (uint i = 0; i < nbToLoad; i++) OnClickFindGhost(GetLogin(favs[i]['key']));
    }
    void InitSoon() {
        sleep(100);
        while (!(hasDoneInit && !isLoading)) yield();
        UpdatePlayerFilter();
    }
    void OnMapChange() override {
        PlayersTab::OnMapChange();
        if (S_AutoloadFavoritedPlayers) startnew(CoroutineFunc(AutoloadFavoritePlayers));
    }
    void UpdatePlayerFilter() override {
        filteredPlayers = {};
        GetFavoritesFromNameFilter(m_PlayerFilter, filteredPlayers);
    }
}
class FunctionHookHelper : HookHelper {
    uint64 cavePtr;
    uint64 functionPtr;
    int32  origCallRelOffset;
    FunctionHookHelper(const string&in pattern, uint offset, uint padding, const string&in functionName, Dev::PushRegisters pushRegs = Dev::PushRegisters::SSE, bool findPtrEarly = false) {
        super(pattern, offset, padding, functionName, pushRegs, findPtrEarly);
    }
    bool Apply() override {
        if (hookInfo !is null) return true;
        if (!HookHelper::Apply()) return false;
        log_debug("FunctionHookHelper::Apply for " + functionName);
        cavePtr = patternPtr + offset + 5 + Dev::ReadInt32(patternPtr + offset + 1);
        origCallRelOffset = Dev::ReadInt32(cavePtr + 1);
        functionPtr = patternPtr + offset + 5 + origCallRelOffset;
        auto newCallRelOffset = int32(functionPtr - cavePtr - 5);
        if (cavePtr + 5 + newCallRelOffset != patternPtr + offset + 5 + origCallRelOffset) {
            NotifyWarning("bad new call offset. cavePtr: " + cavePtr + ", newCallRelOffset: " + newCallRelOffset + ", origCallRelOffset: " + origCallRelOffset + ", functionPtr: " + functionPtr + ", patternPtr: " + patternPtr + ", offset: " + offset);
            HookHelper::Unapply();
            return false;
        }
        Dev::Write(cavePtr + 1, newCallRelOffset);
        return true;
    }
    bool Unapply() override {
        if (hookInfo is null) return true;
        if (functionPtr == 0 || cavePtr == 0) {
            NotifyWarning("bad function ptr or cave ptr. function ptr: " + functionPtr + ", cave ptr: " + cavePtr + ". Failed to unapply hook for " + functionName);
            return false;
        }
        Dev::Write(cavePtr + 1, origCallRelOffset);
        return HookHelper::Unapply();
    }
}
class FunctionHookHelperAsync : FunctionHookHelper {
    bool keepLooping    = true;
    bool setAppliedFlag = false;
    bool setAppliedVal  = false;
    FunctionHookHelperAsync(const string&in pattern, uint offset, uint padding, const string&in functionName, Dev::PushRegisters pushRegs = Dev::PushRegisters::SSE, bool findPtrEarly = false) {
        super(pattern, offset, padding, functionName, pushRegs, findPtrEarly);
        startnew(CoroutineFunc(_InnerLoop));
    }
    void _InnerLoop() {
        while (keepLooping) {
            yield();
            if (setAppliedFlag) {
                setAppliedFlag = false;
                SetApplied(setAppliedVal);
            }
        }
    }
    void SetAppliedSoon(bool v) {
        setAppliedFlag = true;
        setAppliedVal = v;
    }
    void Stop() {
        keepLooping = false;
        Unapply();
    }
}
class GhostBitReader {
    uint64 basePtr;
    int    Length;
    int    Position;
    GhostBitReader(uint64 _basePtr, int numBits) {
        basePtr = _basePtr;
        Length = numBits;
        Position = 0;
    }
    uint8 ReadBit() {
        if (Position >= Length) return 0;
        auto result = (Dev::ReadUInt8(basePtr + (Position >> 3)) & (1 << (Position & 7))) != 0;
        Position++;
        return result ? 1 : 0;
    }
    uint64 ReadNumber(int bits) {
        uint64 res = 0;
        for (int i = 0; i < bits; i++) res |= ReadBit() << i;
        return res;
    }
}
class GhostFinder {
    Json::Value@[] apiRespForTimes;
    bool           gotTopRecords = false;
    bool           initStarted   = false;
    nat2[]         knownTimes;
    string         uid;
    GhostFinder() {
        trace('GhostFinder init');
        uid = GetApp().RootMap is null ? "" : GetApp().RootMap.EdChallengeId;
    }
    void AddJsonTime(ref@ jsonObj) {
        auto j = cast<Json::Value>(jsonObj);
        uint rank = j['position'];
        uint time = j['score'];
        j['time'] = time;
        string accountId = j['accountId'];
        string login = NadeoServices::AccountIdToLogin(accountId);
        string name = NadeoServices::GetDisplayNameAsync(accountId);
        j['login'] = login;
        j['name'] = name;
        AddLogin(accountId, login, name);
        bool inserted = false;
        if (knownTimes.Length > 0 && rank < knownTimes[knownTimes.Length-1].x) {
            for (uint i = 0; i < knownTimes.Length; i++) {
                if (rank > knownTimes[i].x) continue;
                knownTimes.InsertAt(i, nat2(rank, time));
                apiRespForTimes.InsertAt(i, j);
                inserted = true;
                break;
            }
        }
        if (!inserted) {
            knownTimes.InsertLast(nat2(rank, time));
            apiRespForTimes.InsertLast(j);
        }
    }
    void Init() {
        if (initStarted) return;
        initStarted = true;
        log_trace('GhostFinder.Init');
        while (!S_ShowWindow) yield();
        if (uid != s_currMap) return;
        log_trace('GhostFinder.Init running');
        log_trace('done load nb players');
        auto path = "/api/token/leaderboard/group/Personal_Best/map/" + uid + "/top?onlyWorld=true&length=100";
        AssertGoodPath(path);
        auto route = NadeoServices::BaseURLLive() + path;
        NadeoServices::AddAudience("NadeoLiveServices");
        while (!NadeoServices::IsAuthenticated("NadeoLiveServices")) yield();
        log_trace("[FetchLiveEndpoint] Requesting: " + route);
        auto req = NadeoServices::Get("NadeoLiveServices", route);
        req.Start();
        while (!req.Finished()) yield();
        auto arr = req.Json()['tops'][0]['top'];
        awaitable@[] coros;
        for (uint i = 0; i < arr.Length; i++) coros.InsertLast(startnew(CoroutineFuncUserdata(AddJsonTime), arr[i]));
        await(coros);
        gotTopRecords = true;
        log_trace('done load top records');
        log_trace('GhostFinder.Init complete');
    }
}
class GhostInputRow {
    int            cpNumber = 0;
    TmInputChange@ input;
    bool           isFinish = false;
    int64          time;
    GhostInputRow(TmInputChange@ c) {
        @input = c;
        time = c is null ? 0 : c.Time;
    }
    GhostInputRow(int number, int64 t, bool finish) {
        cpNumber = number;
        isFinish = finish;
        time = t;
    }
    bool get_IsCheckpoint() {
        return input is null && (cpNumber > 0 || isFinish);
    }
}
class GhostInputsParser {
    GhostBitReader@  buf;
    bool             curBrake = false;
    uint8            curChar = 0;
    bool             curGas = false;
    bool             curHorn = false;
    uint16           curMouseX = 0;
    uint16           curMouseY = 0;
    int8             curSteer = 0;
    uint64           curStates = 0;
    TmInputChange@[] inputs;
    ReferencedGhost@ rGhost;
    bool             sameChar = false;
    bool             sameVech = false;
    EStart           started = EStart::NotStarted;
    int              tickIx;
    int              ticks;
    GhostInputsParser(CGameCtnGhost@ ghost) {
        @rGhost = ReferencedGhost(ghost);
        if (ghost is null) throw("GetRawGhostInputDataReader: null ghost");
        auto dataPtr = DGameCtnGhost(ghost).Inputs.GetPlayerInput(0).GetUint64(0x10);
        if (dataPtr == 0) throw("ghost has no input data pointer");
        auto data = DGameCtnGhost_PlayerInputData(dataPtr);
        if (data.BytesPtr == 0 || data.BytesLen == 0 || data.BytesLen > 4 * 1024 * 1024) throw("ghost input data buffer looks invalid (ptr/len)");
        @buf = GhostBitReader(data.BytesPtr, int(data.BytesLen) * 8);
        ticks = DGameCtnGhost(ghost).Inputs.GetPlayerInput(0).ticks;  // GOLF: why do we do this twice?
        if (ticks < 0 || uint(ticks) > 4 * 1024 * 1024) throw("ghost input tick count looks invalid (" + ticks + ")");
    }
    ~GhostInputsParser() {
        if (rGhost is null) return;
        rGhost.Release();
        @rGhost = null;
    }
    bool ParseChunk(int budgetMs) {
        int sliceStart = Time::Now;
        while (tickIx < ticks) {
            ParseTick();
            if ((tickIx & 255) == 0 && Time::Now - sliceStart >= budgetMs) break;
        }
        return tickIx >= ticks;
    }
    void ParseTick() {
        int i = tickIx;
        bool different = false;
        bool sameState = buf.ReadBit() == 1;
        if (!sameState) {
            bool onlyHorn = buf.ReadBit() > 0;
            uint64 states = onlyHorn ? buf.ReadNumber(2) : buf.ReadNumber(34);
            if (started == EStart::NotStarted) {
                started = EStart(uint(states) & 3);
                if (started == EStart::VehicleMix) started = EStart::Vehicle;
            }
            if (onlyHorn) curStates = (GhostInputWithoutPulse(curStates) & ~uint64(0x60)) | (states << 5);
            else curStates = states;
            curHorn = (curStates & (0x3 << 5)) != 0;
            different = true;
        } else curStates = GhostInputWithoutPulse(curStates);
        bool sameMouse = buf.ReadBit() > 0;
        if (!sameMouse) {
            curMouseX = uint16(buf.ReadNumber(16));
            curMouseY = uint16(buf.ReadNumber(16));
            different = true;
        }
        switch (started) {
            case EStart::Character:
                sameChar = buf.ReadBit() > 0;
                if (!sameChar) {
                    curChar = uint8(buf.ReadNumber(8));
                    different = true;
                }
                break;
            case EStart::Vehicle:
                sameVech = buf.ReadBit() > 0;
                if (!sameVech) {
                    curSteer = int8(buf.ReadNumber(8));
                    curGas = buf.ReadBit() > 0;
                    curBrake = buf.ReadBit() > 0;
                    different = true;
                }
        }
        if (different) inputs.InsertLast(TmInputChange(i, curStates, curMouseX, curMouseY, curSteer, curGas, curBrake, curHorn, curChar));
        tickIx = i + 1;
    }
}
class GhostInputsLoader {
    string                         cancelReason;
    Ghosts_PP::CheckpointIxTime@[] cps;
    uint64                         devCpPtr;
    ClearTask@                     devTask;
    int64                          endMs;
    string                         error;
    bool                           failed          = false;
    bool                           finished        = false;
    uint                           gen;
    CGameCtnGhost@                 ghost;
    SaveGhostsTab@                 owner;
    GhostInputsParser@             parser;
    GhostInputRow@[]               rows;
    int                            rowsFromChanges = -1;
    GhostInputsSource              source;
    int64                          startMs;
    bool get_Active() {
        return !finished && !failed && cancelReason.Length == 0;
    }
    int get_ChangesCount() {
        return parser is null ? 0 : parser.inputs.Length;
    }
    int64 get_ElapsedMs() {
        return (endMs > 0 ? endMs : Time::Now) - startMs;
    }
    string get_EtaText() {
        return parser is null || parser.tickIx < 256 ? "estimating…" : "ETA " + Time::Format(ElapsedMs * int64(parser.ticks - parser.tickIx) / parser.tickIx);
    }
    float get_Progress() {
        return parser is null || parser.ticks <= 0 ? 0.0f : float(parser.tickIx) / float(parser.ticks);
    }
    GhostInputsLoader(CGameCtnGhost@ g, uint generation, SaveGhostsTab@ tab, GhostInputsSource src = GhostInputsSource::ClipManager) {
        @ghost = g;
        @owner = tab;
        source = src;
        devCpPtr = src == GhostInputsSource::DevDataFileMgr ? Dev::GetOffsetUint64(GetApp(), O_APP_CURR_PG) : 0;
        gen = generation;
        startMs = Time::Now;
        @parser = GhostInputsParser(g);
        try {
            cps = Ghosts_PP::GetGhostCheckpoints(g);
        } catch {
            warn("Ghost Inputs: checkpoints unavailable: " + getExceptionInfo());
        }
    }
    void _ReleaseDevTask() {
        if (devTask is null) return;
        ClearTask@ task = devTask;
        @devTask = null;
        task.Release();
    }
    void EnsureRows() {
        int n = parser is null ? 0 : parser.inputs.Length;
        if (rowsFromChanges == n) return;
        GhostInputRow@[] merged;
        uint ii = 0;
        uint ci = 0;
        while (ii < uint(n) || ci < cps.Length) {
            bool takeCp = ii >= uint(n);
            if (!takeCp && ci < cps.Length && cps[ci].Time < parser.inputs[ii].Time) takeCp = true;
            if (takeCp) {
                bool finish = ci + 1 == cps.Length;
                merged.InsertLast(GhostInputRow(int(ci) + 1, cps[ci].Time, finish));
                ci++;
            } else {
                merged.InsertLast(GhostInputRow(parser.inputs[ii]));
                ii++;
            }
        }
        rows = merged;
        rowsFromChanges = n;
    }
    void Run() {
        try {
            while (true) {
                if (!StillCurrent()) {
                    _ReleaseDevTask();
                    return;
                }
                if (parser.ParseChunk(8)) break;
                yield();
            }
            finished = true;
            endMs = Time::Now;
            _ReleaseDevTask();
            trace("Ghost Inputs: parsed " + ChangesCount + " input changes from " + parser.ticks + " ticks in " + ElapsedMs + " ms");
        } catch {
            failed = true;
            endMs = Time::Now;
            _ReleaseDevTask();
            error = getExceptionInfo();
            warn("Ghost Inputs: parse failed at tick " + parser.tickIx + "/" + parser.ticks + " (" + ChangesCount + " changes parsed): " + error);
        }
    }
    bool StillCurrent() {
        if (owner is null || gen != owner.inputsGen) cancelReason = "superseded";
        else if (!owner.showInputsWindow) cancelReason = "window closed";
        else if (source == GhostInputsSource::DevDataFileMgr) {
            if (Dev::GetOffsetUint64(GetApp(), O_APP_CURR_PG) == devCpPtr) return true;
            cancelReason = "playground changed";
        } else {
            auto mgr = Get(GetApp());
            if (mgr is null) cancelReason = "no ghost manager";
            else {
                for (uint i = 0; i < mgr.Ghosts.Length; i++) if (mgr.Ghosts[i].GhostModel is ghost) return true;
                cancelReason = "ghost unloaded";
            }
        }
        endMs = Time::Now;
        trace("Ghost Inputs: parse cancelled (" + cancelReason + ") at tick " + parser.tickIx + "/" + parser.ticks);
        return false;
    }
}
class HookHelper {
    string             functionName;
    Dev::HookInfo@     hookInfo;
    int                offset;
    uint               padding;
    string             pattern;
    uint64             patternPtr;
    Dev::PushRegisters pushReg;
    HookHelper(const string&in pattern, int offset, uint padding, const string&in functionName, Dev::PushRegisters pushRegs = Dev::PushRegisters::SSE, bool findPtrEarly = false) {
        this.pattern = pattern;
        this.offset = offset;
        this.padding = padding;
        this.functionName = functionName;
        this.pushReg = pushRegs;
        startnew(CoroutineFunc(_RegisterUnhookCall));
        if (findPtrEarly) patternPtr = Dev::FindPattern(pattern);
    }
    ~HookHelper() {
        Unapply();
    }
    void _RegisterUnhookCall() {
        unapplyHookFns.InsertLast(UnapplyHookFn(this.Unapply));
    }
    bool Apply() {
        if (hookInfo !is null) return false;
        if (patternPtr == 0) patternPtr = Dev::FindPattern(pattern);
        if (patternPtr == 0) {
            warn_every_60_s("Failed to apply hook for " + functionName + " (pattern ptr == 0)");
            return false;
        }
        @hookInfo = Dev::Hook(uint64(int64(patternPtr) + offset), padding, functionName, pushReg);
        if (hookInfo is null) {
            warn_every_60_s("Failed to apply hook for " + functionName + " (hookInfo == null)");
            return false;
        }
        log_debug("Hook applied for " + functionName + " at " + Text::FormatPointer(patternPtr + offset));
        return true;
    }
    void SetApplied(bool v) {
        if (v && hookInfo !is null || !v && hookInfo is null) return;
        if (v) Apply();
        else Unapply();
    }
    void Toggle() {
        SetApplied(hookInfo is null);
    }
    bool Unapply() {
        if (hookInfo is null) return false;
        Dev::Unhook(hookInfo);
        @hookInfo = null;
        return true;
    }
}
class HttpResponse {
    string        _body;
    MemoryBuffer@ _buf;
    dictionary    headers;
    int           status = 405;
    string get_body() {
        return _body;
    }
    void set_body(const string&in value) {
        _body = value;
        headers['Content-Length'] = tostring(value.Length);
    }
    HttpResponse() {
        InitHeaders(0);
    }
    HttpResponse(int status, const string&in body = "") {
        InitHeaders(body.Length);
        this.status = status;
        this.body = body;
    }
    HttpResponse(int status, MemoryBuffer@ buf) {
        buf.Seek(0);
        InitHeaders(buf.GetSize(), "application/octet-stream");
        this.status = status;
        @this._buf = buf;
    }
    void InitHeaders(uint contentLength, const string&in contentType = "text/plain") {
        headers['Content-Length'] = tostring(contentLength);
        headers['Content-Type'] = contentType;
        headers['Server'] = "AngelScript HttpServer " + Meta::ExecutingPlugin().Version;
        headers['Connection'] = "close";
    }
    const string StatusMsgText() {
        switch (status) {
            case 200: return "OK";
            case 404: return "Not Found";
            case 405: return "Method Not Allowed";
            case 500: return "Internal Server Error";
        }
        if (status < 300) return "OK?";
        if (status < 400) return "Redirect?";
        if (status < 500) return "Request Error?";
        return "Server Error?";
    }
}
class HttpServer {
    string       host  = "localhost";
    uint16       port  = 29805;
    Net::Socket@ socket;
    ServerState  state = ServerState::NotStarted;
    HttpServer(uint16 port) {
        this.port = port;
    }
    HttpServer(const string&in hostname) {
        this.host = hostname;
    }
    HttpServer(const string&in hostname, uint16 port) {
        this.port = port;
        this.host = hostname;
    }
    void AcceptConnections() {
        while (state == ServerState::Running) {
            yield();
            auto client = socket.Accept();
            if (client is null) continue;
            log_info("Accepted new client // Remote: " + client.GetRemoteIP());
            startnew(CoroutineFuncUserdata(this.RunClient), client);
        }
    }
    void RunClient(ref@ clientRef) {
        auto client = cast<Net::Socket>(clientRef);
        if (client is null) return;
        uint clientStarted = Time::Now;
        while (Time::Now - clientStarted < 10000 && client.Available() == 0) yield();
        if (client.Available() == 0) {
            log_info("Timing out client: " + client.GetRemoteIP());
            client.Close();
            return;
        }
        string reqLine;
        if (!client.ReadLine(reqLine)) {
            log_warn("RunRequest: could not read first line!");
        } else {
            reqLine = reqLine.Trim();
            auto reqParts = reqLine.Split(" ", 3);
            log_trace("RunRequest got first line: " + reqLine + " (parts: " + reqParts.Length + ")");
            dictionary headers;
            string nextLine;
            while (true) {
                while (client.Available() == 0) yield();
                client.ReadLine(nextLine);
                nextLine = nextLine.Trim();
                if (nextLine.Length > 0) {
                    auto parts = nextLine.Split(":", 2);
                    if (parts.Length < 2) log_warn("Header line failed to parse: " + nextLine + " // " + parts[0]);
                    else {
                        headers[parts[0]] = parts[1];
                        if (parts[0].ToLower().Contains("authorization")) parts[1] = "<auth omitted>";
                        log_trace("Parsed header line: " + parts[0] + ": " + parts[1]);
                    }
                }
                else break;
            }
            log_trace("Got " + headers.GetSize() + " headers.");
            if (!reqParts[2].StartsWith("HTTP/1.")) {
                log_warn("Unsupported HTTP version: " + reqParts[2]);
            } else {
                MemoryBuffer@ buf;
                if (headers.Exists('Content-Length')) @buf = client.ReadBuffer(Text::ParseInt(string(headers['Content-Length'])));
                if (client.Available() > 0) log_warn("After reading headers and body there are " + client.Available() + " bytes remaining!");
                HttpResponse@ resp = HttpResponse();
                try {
                    log_trace("Route: " + reqParts[1]);
                    if (buf is null) @buf = MemoryBuffer();
                    log_trace("Data length: " + buf.GetSize());
                    if (reqParts[1].StartsWith('/save_ghost/')) {
                        if (reqParts[0] != "POST" && reqParts[0] != "GET") @resp = HttpResponse(405, "Must be a POST or GET request.");
                        else if (!reqParts[1].ToLower().EndsWith(".ghost.gbx")) @resp = _404_Response;
                        else {
                            uint suffix = 0;
                            auto lastSlash = reqParts[1].LastIndexOf("/");
                            if (lastSlash == -1) @resp = HttpResponse(400, "Bad path: " + reqParts[1]);
                            else {
                                auto filename = Net::UrlDecode(reqParts[1].SubStr(lastSlash + 1));
                                auto fullPath = GetGhostFilename(filename);
                                while (IO::FileExists(fullPath)) {
                                    suffix++;
                                    if (suffix >= 100) throw("More than 100 replays with the same filename...");
                                }
                                string folderPath = Path::GetDirectoryName(fullPath);
                                if (reqParts[0] == "GET")
                                    try {
                                        IO::File gfile(fullPath, IO::FileMode::Read);
                                        @resp = HttpResponse(200, gfile.ReadToEnd());
                                    } catch {
                                        @resp = HttpResponse(500, "Exception reading ghost: " + getExceptionInfo());
                                    }
                                else {
                                    if (S_ShowSaveNotifications) Notify("Saving ghost to: " + fullPath);
                                    if (!IO::FolderExists(folderPath)) IO::CreateFolder(folderPath, true);
                                    buf.Seek(0);
                                    IO::File f(GetGhostFilename(filename), IO::FileMode::Write);
                                    f.Write(buf);
                                    f.Close();
                                    @resp = HttpResponse(200, fullPath);
                                }
                            }
                        }
                    } else if (reqParts[1].StartsWith('/get_ghost/')) {
                        if (reqParts[0] != "GET") @resp = HttpResponse(405, "Must be a GET request.");
                        else if (!reqParts[1].StartsWith("/get_ghost/")) @resp = _404_Response;
                        else try {
                            auto key = reqParts[1].Replace("/get_ghost/", "");
                            log_trace('loading ghost: ' + key);
                            if (!Ghosts.Exists(key)) @resp = _404_Response;
                            else {
                                @buf = ReadGhost(key);
                                log_trace('got buf: ' + buf.GetSize());
                                @resp = HttpResponse(200, buf);
                            }
                        } catch {
                            log_warn("Exception in HandleGetGhost: " + getExceptionInfo());
                            @resp = HttpResponse(500);
                        }
                    } else {
                        log_trace("Did not find route.");
                        @resp = _404_Response;
                    }
                } catch {
                    if (S_LogLevel >= LogLevel::Error) error("[ERROR] Exception in RequestHandler: " + getExceptionInfo());
                    resp.status = 500;
                    resp.body = "Exception: " + getExceptionInfo();
                }
                auto keys = resp.headers.GetKeys();
                for (uint i = 0; i < keys.Length; i++) keys[i] += keys[i].ToLower().Contains("authorization") ? ": <auth omitted>" : ": " + string(resp.headers[keys[i]]);
                string fullResponse = reqParts[2] + " " + resp.status + " " + resp.StatusMsgText() + "\r\n" + Text::Join(keys, "\r\n") + "\r\n\r\n" + resp.body;
                auto respBuf = MemoryBuffer();
                respBuf.Write(fullResponse);
                log_debug("Response: " + fullResponse);
                if (resp._buf !is null) {
                    resp._buf.Seek(0);
                    respBuf.WriteFromBuffer(resp._buf, resp._buf.GetSize());
                }
                respBuf.Seek(0);
                client.Write(respBuf, respBuf.GetSize());
                log_info("[" + Time::Stamp + " | " + client.GetRemoteIP() + "] " + reqParts[0] + " " + reqParts[1] + " " + resp.status);
                log_trace("Completed request.");
            }
        }
        log_trace("Closing client.");
        client.Close();
    }
}
class Intervals : Tab {
    Intervals() {
        super("Between");
    }
    void DrawInner() override {
        UI::Text(Name + "...");
    }
}
class LeaderboardTab : Tab {
    string[] loading;
    LeaderboardTab() {
        super("Leaderboard");
    }
    void DrawInner() override {
        if (g_GhostFinder is null) return;
        if (!g_GhostFinder.initStarted) startnew(CoroutineFunc(g_GhostFinder.Init));
        if (!g_GhostFinder.gotTopRecords) {
            UI::Text("Loading...");
            return;
        }
        UI::PushStyleColor(UI::Col::TableRowBgAlt, vec4(.3));
        if (UI::BeginTable("leaderboard", 5, TABLE_FLAGS)) {
            UI::TableSetupColumn("Rank", UI::TableColumnFlags::WidthFixed, 40.);
            UI::TableSetupColumn("Fav", UI::TableColumnFlags::WidthFixed, 40.);
            UI::TableSetupColumn("Name", UI::TableColumnFlags::WidthStretch);
            UI::TableSetupColumn("Time", UI::TableColumnFlags::WidthFixed, 80.);
            UI::TableSetupColumn("Load", UI::TableColumnFlags::WidthFixed, 50.);
            UI::ListClipper clip(g_GhostFinder.knownTimes.Length);
            while (clip.Step())
                for (int i = clip.DisplayStart; i < clip.DisplayEnd; i++) {
                    UI::PushID(i);
                    UI::TableNextColumn();
                    UI::AlignTextToFramePadding();
                    UI::Text(tostring(g_GhostFinder.knownTimes[i].x) + ".");
                    UI::TableNextColumn();
                    DrawPlayerFavButton(g_GhostFinder.apiRespForTimes[i]['login']);
                    UI::TableNextColumn();
                    UI::Text(string(g_GhostFinder.apiRespForTimes[i]['name']));
                    UI::TableNextColumn();
                    UI::Text(Time::Format(g_GhostFinder.knownTimes[i].y));
                    UI::TableNextColumn();
                    UI::BeginDisabled(loading.Find(g_GhostFinder.apiRespForTimes[i]['accountId']) != -1);
                    if (UI::Button("Load##" + g_GhostFinder.knownTimes[i].x)) startnew(CoroutineFuncUserdata(this.LoadRecord), g_GhostFinder.apiRespForTimes[i]);
                    UI::EndDisabled();
                    UI::PopID();
                }
            UI::EndTable();
        }
        UI::PopStyleColor();
    }
    void LoadRecord(ref@ refJson) {
        auto j = cast<Json::Value>(refJson);
        auto wsid = j['accountId'];
        bool doNotLoad = loading.Find(wsid) != -1 || IsGhostLoaded(j);
        loading.InsertLast(wsid);
        if (doNotLoad) {
            Notify("Ghost already loaded: " + string(j['name']) + " / " + Time::Format(int(j['time'])));
            sleep(1000);
        } else SendEvent_TMGame_Record_Toggle(wsid);
        auto ix = loading.Find(wsid);
        if (ix >= 0) loading.RemoveAt(ix);
    }
    void OnMapChange() override {
        loading = {};
    }
}
class LoadGhostsTab : Tab {
    LoadGhostsTab() {
        super("Load Ghosts");
    }
    void DrawInner() override {
        UI::BeginTabBar("ghosts++ load tabs");
        g_Favorites.Draw();
        g_Players.Draw();
        g_Saved.Draw();
        g_Medals.Draw();
        g_LeaderboardTab.Draw();
        g_UrlTab.Draw();
        UI::EndTabBar();
    }
}
class MedalsTab : Tab {
    int[] medals = array<int>(5, -1);
    MedalsTab() {
        super("Medals");
        startnew(CoroutineFunc(this.PopulateMedalTimes));
    }
    uint nbGhosts = 2;
    void DrawInner() override {
        UI::AlignTextToFramePadding();
        UI::Text("Load Medal Ghosts:");
        UI::Indent();
        UI::BeginDisabled(isLoadingGhosts);
        UI::SetNextItemWidth(100.);
        nbGhosts = Math::Clamp(UI::InputInt("Number of ghosts", nbGhosts), 1, 2);
        if (medals[4] > 0 && UI::Button(Time::Format(medals[4]) + " / Champion Medal Ghosts")) LoadGhostsNear(medals[4], nbGhosts);
        if (UI::Button(Time::Format(medals[3]) + " / AT Medal Ghosts")) LoadGhostsNear(medals[3], nbGhosts);
        if (UI::Button(Time::Format(medals[2]) + " / Gold Medal Ghosts")) LoadGhostsNear(medals[2], nbGhosts);
        if (UI::Button(Time::Format(medals[1]) + " / Silver Medal Ghosts")) LoadGhostsNear(medals[1], nbGhosts);
        if (UI::Button(Time::Format(medals[0]) + " / Bronze Medal Ghosts")) LoadGhostsNear(medals[0], nbGhosts);
        UI::EndDisabled();
        UI::Unindent();
    }
    void OnMapChange() override {
        if (s_currMap.Length == 0) return;
        medals[0] = medals[1] = medals[2] = medals[3] = medals[4] = -1;
        startnew(CoroutineFunc(this.PopulateMedalTimes));
    }
    void PopulateMedalTimes() {
        while (GetApp().PlaygroundScript !is null && GetApp().PlaygroundScript.Now < 5000) yield();
        if (GetApp().PlaygroundScript is null) return;
        auto map = GetApp().RootMap;
        if (map is null) return;
        medals[0] = map.TMObjective_BronzeTime;
        medals[1] = map.TMObjective_SilverTime;
        medals[2] = map.TMObjective_GoldTime;
        medals[3] = map.TMObjective_AuthorTime;
#if DEPENDENCY_CHAMPIONMEDALS
        if (Meta::GetPluginFromID("ChampionMedals").Enabled) {
            medals[4] = ChampionMedals::GetCMTime();
            if (medals[4] < 1) {
                sleep(2500);
                medals[4] = ChampionMedals::GetCMTime();
            }
        }
#else
        medals[4] = -1;
#endif
    }
}
class MemPatcher {
    bool      applied;
    string[]@ expected;
    string[]@ newBytes;
    uint16[]@ offsets;
    string[]  origBytes;
    string    patternDisplay;
    string[]@ patterns;
    uint64    ptr;
    MemPatcher(const string&in pattern, uint16[]@ offsets, string[]@ newBytes, string[]@ expected = {}) {
        Setup({ pattern }, offsets, newBytes, expected);
    }
    void Setup(string[]@ patterns, uint16[]@ offsets, string[]@ newBytes, string[]@ expected = {}) {
        @this.patterns = patterns;
        patternDisplay = Json::Write(patterns.ToJson());
        @this.newBytes = newBytes;
        @this.offsets = offsets;
        @this.expected = expected;
        this.origBytes.Resize(newBytes.Length);
        origBytes.Resize(newBytes.Length);
        for (uint i = 0; i < patterns.Length; i++) {
            ptr = Dev::FindPattern(patterns[i]);
            if (ptr != 0) {
                trace('Found: ' + patterns[i] + ' at ' + Text::FormatPointer(ptr));
                for (uint j = 0; j < newBytes.Length; j++) origBytes[j] = Dev::Read(ptr + offsets[j], (newBytes[j].Trim().Length + 1) / 3);
                break;
            }
        }
        applied = false;
        if (ptr == 0) NotifyError("MemPatcher: Pattern(s) not found: " + Json::Write(patterns.ToJson()));
    }
    ~MemPatcher() {
        Unapply();
    }
    void Apply() {
        if (applied || ptr == 0) return;
        applied = true;
        for (uint i = 0; i < newBytes.Length; i++) {
            if (expected.Length > i && expected[i] != "") {
                if (newBytes[i].Length == 0) throw("empty newBytes passed");
                string orig = Dev::Read(ptr + offsets[i], (newBytes[i].Trim().Length + 1) / 3);
                if (orig != expected[i]) {
                    NotifyError("MemPatcher: Expected " + expected[i] + " at " + offsets[i] + " but found " + orig);
                    return;
                }
            }
            auto expectedOrig = Dev::Patch(ptr + offsets[i], newBytes[i]);
            if (i >= origBytes.Length || origBytes[i] != expectedOrig) warn("MemPatcher: Patching failed at +0x" + Text::Format("%04x", offsets[i]) + " with " + newBytes[i] + " (was " + expectedOrig + ", expected " + (origBytes.Length > i ? origBytes[i] : "UNKNOWN") + ")");
            log_trace('Patched: ' + patternDisplay + ' at +0x' + Text::Format("%04x", offsets[i]) + ' with ' + newBytes[i] + ' (was ' + origBytes[i] + ')');
        }
    }
    void Unapply() {
        if (!applied || ptr == 0) return;
        applied = false;
        for (uint i = 0; i < newBytes.Length; i++) Dev::Patch(ptr + offsets[i], origBytes[i]);
    }
}
class NearTime : Tab {
    NearTime() {
        super("Time");
    }
    void DrawInner() override {
        UI::Text(Name + "...");
    }
}
class PBTab : Tab {
    int pbTime = -1;
    PBTab() {
        super("Near PB");
    }
    void DrawInner() override {
        UI::Text("Ranks Below PB");
    }
    void OnMapChange() override {
        pbTime = -1;
        auto cmap = GetApp().Network.ClientManiaAppPlayground;
        if (GetApp().RootMap is null || cmap is null || cmap.ScoreMgr is null) return;
        pbTime = cmap.ScoreMgr.Map_GetRecord_v2(cmap.UserMgr.Users.Length == 0 ? MwId(256) : cmap.UserMgr.Users[0].Id, GetApp().RootMap.EdChallengeId, "PersonalBest", "", "TimeAttack", "");
    }
}
class PlayersTab : Tab {
    Json::Value@[] filteredPlayers;
    string[]       loading;
    bool           loadingWsid = false;
    string         m_PlayerFilter;
    PlayersTab() {
        super("Players");
    }
    void AddWSID(const string&in wsid) {
        string login;
        try {
            login = NadeoServices::AccountIdToLogin(wsid);
        } catch {
            NotifyError("Invalid WSID: " + wsid);
            return;
        }
        loadingWsid = true;
        auto name = NadeoServices::GetDisplayNameAsync(wsid);
        AddLogin(wsid, login, name);
        NotifySuccess("Added player to player cache: " + name);
        loadingWsid = false;
        m_PlayerFilter = name;
        startnew(CoroutineFunc(UpdatePlayerFilter));
    }
    void DrawInner() override {
        bool changed;
        UI::BeginDisabled(loadingWsid);
        UI::SetNextItemWidth(UI::GetWindowContentRegionWidth() * .5);
        m_PlayerFilter = UI::InputText("Filter", m_PlayerFilter, changed);
        if (m_PlayerFilter.Length == 36 && m_PlayerFilter[8] == 0x2d && m_PlayerFilter[13] == 0x2d && m_PlayerFilter[18] == 0x2d && m_PlayerFilter[23] == 0x2d) {
            UI::SameLine();
            if (UI::Button(Icons::Plus + "##add-wsid")) startnew(CoroutineFuncUserdataString(this.AddWSID), m_PlayerFilter);
        }
        UI::EndDisabled();
        UI::SameLine();
        if (UI::Button("Reset##playersfilter")) {
            m_PlayerFilter = "";
            changed = true;
        }
        if (changed) startnew(CoroutineFunc(UpdatePlayerFilter));
        UI::Separator();
        auto players = (m_PlayerFilter.Length > 0) ? filteredPlayers : LoginsArr;
        UI::PushStyleColor(UI::Col::TableRowBgAlt, vec4(.3));
        if (UI::BeginTable("players", 3, TABLE_FLAGS)) {
            UI::TableSetupColumn("Fav Player", UI::TableColumnFlags::WidthFixed, 40.);
            UI::TableSetupColumn("Name", UI::TableColumnFlags::WidthStretch);
            UI::TableSetupColumn("Find Ghost", UI::TableColumnFlags::WidthFixed, 100.);
            UI::ListClipper clip(players.Length);
            while (clip.Step())
                for (int i = clip.DisplayStart; i < clip.DisplayEnd; i++) {
                    if (i >= int(players.Length)) break;
                    auto j = players[i];
                    if (j.GetType() !=  Json::Type::Object) {
                        warn('not obj: ' + Json::Write(j));
                        @j = Json::Object();
                        j['key'] = 'unknown';
                        j['names'] = Json::Object();
                        j['names']['< UNK ERROR >'] = 1;
                    }
                    auto jNames = j['names'];
                    if (jNames.GetType() != Json::Type::Object) break;
                    auto names = jNames.GetKeys();
                    string namesStr = Text::Join(names, ", ");
                    string login = j['key'];
                    UI::PushID(i);
                    UI::TableNextRow();
                    UI::TableNextColumn();
                    DrawPlayerFavButton(login);
                    UI::TableNextColumn();
                    UI::AlignTextToFramePadding();
                    UI::Text((i + 1) + ". " + namesStr);
                    UI::TableNextColumn();
                    UI::BeginDisabled(loading.Find(login) >= 0);
                    if (UI::Button("Find Ghost##" + i)) OnClickFindGhost(j);
                    UI::EndDisabled();
                    UI::PopID();
                }
            UI::EndTable();
        }
        UI::PopStyleColor(1);
    }
    void FindAndLoadGhost(ref@ r) {
        auto j = cast <Json::Value>(r);
        trace(Json::Write(j));
        string wsid = j['wsid'];
        auto names = j['names'].GetKeys();
        Update_ML_SetGhostLoading(wsid);
        LoadGhostOfPlayer(wsid, s_currMap, Text::Join(names, ", "));
        Update_ML_SetGhostLoaded(wsid);
    }
    void OnClickFindGhost(Json::Value@ j) {
        loading.InsertLast(string(j['key']));
        startnew(CoroutineFuncUserdata(this.FindAndLoadGhost), j);
    }
    void OnMapChange() override {
        loading = {};
    }
    void UpdatePlayerFilter() {
        filteredPlayers = {};
        GetPlayersFromNameFilter(m_PlayerFilter, filteredPlayers);
    }
}
class RawBuffer {
    uint64 ptr;
    uint   size;
    bool   structBehindPtr = false;
    uint get_Length() {
        return Dev::ReadUInt32(ptr + 0x8);
    }
    RawBuffer(uint64 bufPtr, uint structSize = 0x8, bool structBehindPointer = false) {
        _Setup(bufPtr, structSize, structBehindPointer);
    }
    RawBufferElem@ opIndex(uint i) {
        if (i >= Length) throw("RawBufferElem out of range!");
        uint64 ptr2 = Dev::ReadUInt64(ptr);
        uint elStartOffset = i * size;
        if (structBehindPtr) {
            ptr2 = Dev::ReadUInt64(ptr2 + i * 0x8);
            elStartOffset = 0;
        }
        return RawBufferElem(ptr2 + elStartOffset, size);
    }
    void _Setup(uint64 bufPtr, uint structSize, bool structBehindPtr) {
        if (bufPtr > 0x40000000000 || bufPtr % 8 != 0 || bufPtr == 0) throw("Bad buffer pointer: " + Text::FormatPointer(bufPtr));
        this.ptr = bufPtr;
        size = structSize;
        this.structBehindPtr = structBehindPtr;
    }
}
class RawBufferElem {
    uint64 ptr;
    uint   size;
    RawBufferElem(uint64 ptr, uint size) {
        this.ptr = ptr;
        this.size = size;
    }
    uint64 opIndex(uint i) {
        uint o = i * 0x8;
        CheckOffset(o, 8);
        return ptr + o;
    }
    void CheckOffset(uint o, uint len) {
        if (o + len > size) throw("index out of range: " + o + " + " + len);
    }
    RawBuffer@ GetBuffer(uint o, uint size) {
        CheckOffset(o, 16);
        return RawBuffer(ptr + o, size, false);
    }
    int32 GetInt32(uint o) {
        CheckOffset(o, 4);
        return Dev::ReadInt32(ptr + o);
    }
    uint8 GetUint8(uint o) {
        CheckOffset(o, 1);
        return Dev::ReadUInt8(ptr + o);
    }
    uint32 GetUint32(uint o) {
        CheckOffset(o, 4);
        return Dev::ReadUInt32(ptr + o);
    }
    uint64 GetUint64(uint o) {
        CheckOffset(o, 8);
        return Dev::ReadUInt64(ptr + o);
    }
    void SetInt32(uint o, int value) {
        CheckOffset(o, 4);
        Dev::Write(ptr + o, value);
    }
    void SetUint32(uint o, uint value) {
        CheckOffset(o, 4);
        Dev::Write(ptr + o, value);
    }
}
class ReferencedGhost {
    CGameCtnGhost@ ghost;
    ReferencedGhost(CGameCtnGhost@ ghost_) {
        if (Reflection::GetRefCount(ghost_) < 1) throw("ghost has no ref count");
        ghost_.MwAddRef();
        @this.ghost = ghost_;
    }
    ~ReferencedGhost() {
        Release();
    }
    void Release() {
        if (ghost !is null) {
            ghost.MwRelease();
            @ghost = null;
        }
    }
}
class ResetHook : MLHook::HookMLEventsByType {
    ResetHook() {
        super("RaceMenuEvent_NextMap");
    }
    void OnEvent(MLHook::PendingEvent@ event) override {
        if (scrubberMgr !is null) scrubberMgr.ResetAll();
    }
}
class SavedTab : Tab {
    bool           cacheLoaded      = false;
    bool           cacheLoadStarted = false;
    Json::Value@[] ghostsForMap;
    string[]       loading;
    SavedTab() {
        super("Saved");
    }
    void CheckLocalCache() {
        if (cacheLoadStarted) return;
        cacheLoadStarted = true;
        startnew(CoroutineFunc(this.LoadCache));
    }
    void ClearLocalCache() {
        cacheLoaded = false;
        cacheLoadStarted = false;
        ghostsForMap.RemoveRange(0, ghostsForMap.Length);
    }
    void DrawInner() override {
        CheckLocalCache();
        if (!cacheLoaded) {
            UI::Text("Loading...");
            return;
        }
        UI::PushStyleColor(UI::Col::TableRowBgAlt, vec4(.3, .3, .3, .3));
        if (UI::BeginTable("saved ghosts", 5, TABLE_FLAGS)) {
            UI::TableSetupColumn("Ix", UI::TableColumnFlags::WidthFixed, 40.);
            UI::TableSetupColumn("Name", UI::TableColumnFlags::WidthStretch);
            UI::TableSetupColumn("Time", UI::TableColumnFlags::WidthFixed, 80.);
            UI::TableSetupColumn("date", UI::TableColumnFlags::WidthFixed, 80.);
            UI::TableSetupColumn("Load", UI::TableColumnFlags::WidthFixed, 50.);
            UI::ListClipper clip(ghostsForMap.Length);
            while (clip.Step()) {
                for (int i = clip.DisplayStart; i < clip.DisplayEnd; i++) {
                    auto j = ghostsForMap[i];
                    string key = j['key'];
                    string name = j.Get('name', "?");
                    string time = Time::Format(j.Get('time', 0));
                    string date = j.Get('date', '?');
                    UI::PushID(i);
                    UI::TableNextRow();
                    UI::TableNextColumn();
                    UI::AlignTextToFramePadding();
                    UI::Text(Text::Format("%02d.", i + 1));
                    UI::TableNextColumn();
                    UI::Text(name);
                    UI::TableNextColumn();
                    UI::Text(time);
                    UI::TableNextColumn();
                    UI::Text(date);
                    UI::TableNextColumn();
                    UI::BeginDisabled(loading.Find(key) >= 0);
                    if (UI::Button("Load##"+i)) startnew(CoroutineFuncUserdata(this.LoadGhost), j);
                    UI::EndDisabled();
                    UI::PopID();
                }
            }
            UI::EndTable();
        }
        UI::PopStyleColor();
    }
    void LoadCache() {
        GetGhostsForMap(s_currMap, ghostsForMap);
        if (ghostsForMap.Length > 1) ghostsForMap.Sort(SortGhosts);
        cacheLoaded = true;
    }
    void LoadGhost(ref@ r) {
        auto j = cast<Json::Value>(r);
        string key = j['key'];
        string name = j['name'];
        string time = Time::Format(int(j['time']));
        loading.InsertLast(key);
        Notify("Loading ghost: " + name + " / " + time);
        if (IsGhostLoaded(j)) {
            NotifyWarning("Ghost already loaded: " + name + " / " + time);
            sleep(1000);
        } else Cache_LoadGhost(key);
        auto ix = loading.Find(key);
        if (ix >= 0) loading.RemoveAt(ix);
    }
    void OnMapChange() override {
        ClearLocalCache();
    }
}
class SaveGhostsTab : Tab {
    uint               inputsGen        = 0;
    GhostInputsLoader@ inputsLoader;
    uint[]             saving;
    bool               showInputsWindow = false;
    bool               watchLoopActive  = false;
    SaveGhostsTab() {
        super("Curr Ghosts");
    }
    void DrawInner() override {
        auto mgr = Get(GetApp());
        if (mgr is null) return;
        if (mgr.Ghosts.Length == 0) {
            UI::Text("No ghosts loaded.");
            return;
        }
        UI::PushStyleColor(UI::Col::TableRowBgAlt, vec4(.3));
        if (UI::BeginTable("save-ghosts", 7, TABLE_FLAGS)) {
            UI::TableSetupColumn("Ix", UI::TableColumnFlags::WidthFixed, 30.);
            UI::TableSetupColumn("Name", UI::TableColumnFlags::WidthStretch);
            UI::TableSetupColumn("Time", UI::TableColumnFlags::WidthFixed, 70.);
            UI::TableSetupColumn("Inputs", UI::TableColumnFlags::WidthFixed, 32.);
            UI::TableSetupColumn("Spectate", UI::TableColumnFlags::WidthFixed, 32.);
            UI::TableSetupColumn("Save", UI::TableColumnFlags::WidthFixed, 32.);
            UI::TableSetupColumn("Unload", UI::TableColumnFlags::WidthFixed, 32.);
            int launchedCpIx = Ghosts_PP::GetLaunchedCpGhostIx(mgr);
            UI::ListClipper clip(mgr.Ghosts.Length);
            while (clip.Step())
                for (int i = clip.DisplayStart; i < Math::Min(clip.DisplayEnd, mgr.Ghosts.Length); i++) {
                    UI::PushID(i);
                    DrawSaveGhost(mgr.Ghosts[i], i, GetInstanceIdAtIx(mgr, i), int(i) == launchedCpIx);
                    UI::PopID();
                }
            UI::EndTable();
        }
        UI::PopStyleColor();
        this.DrawInputs();
    }
    void DrawInputs() {
        if (!showInputsWindow) return;
        UI::SetNextWindowSize(640, 480, UI::Cond::FirstUseEver);
        if (UI::Begin("Ghost Inputs###ghost-inputs", showInputsWindow)) DrawInputsWindowBody();
        UI::End();
    }
    void DrawInputsWindowBody() {
        GhostInputsLoader@ loader = inputsLoader;
        if (loader is null || loader.parser is null) {
            UI::Text("No input data.");
            return;
        }
        TmInputChange@[]@ inputs = loader.parser.inputs;
        loader.EnsureRows();
        GhostInputRow@[]@ rows = loader.rows;
        if (loader.Active) {
            UI::ProgressBar(loader.Progress, vec2(-1, 0), loader.parser.tickIx + " / " + loader.parser.ticks + " ticks · " + loader.EtaText);
            UI::Text(inputs.Length + " input changes (so far) · " + loader.cps.Length + " CPs");
            UI::Dummy(vec2(0, 4));
        } else if (loader.finished) {
            UI::AlignTextToFramePadding();
            UI::Text(inputs.Length + " input changes · " + loader.cps.Length + " CPs · parsed in " + Time::Format(loader.ElapsedMs) + " \\$<\\$ab4 | \\$i Decode of inputs may have errors. Please report issues. \\$>");
            UI::Dummy(vec2(0, 4));
        } else if (loader.failed) {
            UI::Text("Parsing failed at tick " + loader.parser.tickIx + " / " + loader.parser.ticks + " after " + inputs.Length + " changes: " + loader.error);
            UI::Dummy(vec2(0, 4));
        } else {
            UI::Text("Parsing cancelled (" + loader.cancelReason + "); " + inputs.Length + " input changes (partial).");
            UI::Dummy(vec2(0, 4));
        }
        if (rows.Length == 0) return;
        auto flags = UI::TableFlags::RowBg | UI::TableFlags::SizingFixedFit | UI::TableFlags::ScrollY | UI::TableFlags::Resizable | UI::TableFlags::Hideable | UI::TableFlags::Reorderable;
        UI::PushStyleColor(UI::Col::TableRowBgAlt, vec4(.3, .3, .3, .3));
        if (UI::BeginTable("ghost-inputs", 9, flags, UI::GetContentRegionAvail())) {
            UI::TableSetupScrollFreeze(0, 1);
            UI::TableSetupColumn("Time", UI::TableColumnFlags::WidthFixed, 84.);
            UI::TableSetupColumn("Steer", UI::TableColumnFlags::WidthFixed, 64.);
            UI::TableSetupColumn("Acc", UI::TableColumnFlags::WidthFixed, 42.);
            UI::TableSetupColumn("Brk", UI::TableColumnFlags::WidthFixed, 42.);
            UI::TableSetupColumn("Horn", UI::TableColumnFlags::WidthFixed, 46.);
            UI::TableSetupColumn("Respawn", UI::TableColumnFlags::WidthFixed, 84.);
            UI::TableSetupColumn("Mouse", UI::TableColumnFlags::WidthFixed | UI::TableColumnFlags::DefaultHide, 80.);
            UI::TableSetupColumn("Tick", UI::TableColumnFlags::WidthFixed, 50.);
            UI::TableSetupColumn("Slots", UI::TableColumnFlags::WidthStretch);
            UI::TableHeadersRow();
            UI::ListClipper clip(rows.Length);
            while (clip.Step()) for (int i = clip.DisplayStart; i < Math::Min(clip.DisplayEnd, int(rows.Length)); i++) DrawInputsRow(rows[i]);
            UI::EndTable();
        }
        UI::PopStyleColor();
    }
    void DrawSaveGhost(NGameGhostClips_SClipPlayerGhost@ gc, uint i, uint id, bool isLaunchedCp) {
        CGameCtnGhost@ gm = gc.GhostModel;
        auto rt = Time::Format(gm.RaceTime);
        UI::TableNextRow();
        UI::TableNextColumn();
        UI::AlignTextToFramePadding();
        UI::Text(Text::Format("%02d. ", i + 1));
#if SIG_DEVELOPER
        AddSimpleTooltip("InstanceId: " + Text::Format("0x%08x", id));
#endif
        UI::TableNextColumn();
        string name = Text::OpenplanetFormatCodes(gm.GhostNickname);
        if (isLaunchedCp) name += " \\$z\\$888[CP-sync]";
        UI::Text(name);
        if (isLaunchedCp) AddSimpleTooltip("CP-synced flying respawn PB (special clip player)");
        UI::TableNextColumn();
        UI::Text(rt);
        UI::TableNextColumn();
        bool clicked = UI::Button(Icons::ThList + "##" + i);
        AddSimpleTooltip("Inputs");
        if (clicked) ShowInputs(gm);
        UI::TableNextColumn();
        clicked = UI::Button(Icons::Eye + "##" + i);
        AddSimpleTooltip("Spectate");
        if (clicked) {
            auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
            if (ps is null) throw("null playground script");
            if (S_SetGhostAlphaTo1) ps.Ghosts_SetMaxAlpha(S_GhostOpacitySolo);
            g_SaveGhostTab.StartWatchGhostsLoopLoop();
            auto mgr = Get(GetApp());
            auto id_ = GetInstanceIdAtIx(mgr, i);
            if (int(mgr.Ghosts[i].GhostModel.RaceTime) < int(ps.Now) - lastSetStartTime) Call_Ghosts_SetStartTime(ps, ps.Now);
            g_BlockNextGhostsSetTimeAny = true;
            log_info("spectating ghost with instance id: " + id_);
            ps.UnspawnPlayer(cast<CSmScriptPlayer>(cast<CSmPlayer>(GetApp().CurrentPlayground.Players[0]).ScriptAPI));
            ps.UIManager.UIAll.ForceSpectator = true;
            ps.UIManager.UIAll.SpectatorForceCameraType = 3;
            ps.UIManager.UIAll.Spectator_SetForcedTarget_Ghost(MwId(id_));
            if (scrubberMgr !is null && !scrubberMgr.IsStdPlayback) startnew(SetEngineSoundVolumeDB, S_EngineSoundsDB);
        }
        UI::TableNextColumn();
        UI::BeginDisabled(saving.Find(id) >= 0);
        clicked = UI::Button(Icons::FloppyO + "##" + i);
        AddSimpleTooltip("Save " + gm.GhostNickname + "'s " + rt + " ghost for later.");
        if (clicked) startnew(CoroutineFuncUserdata(SaveGhost), gm);
        UI::EndDisabled();
        UI::TableNextColumn();
        clicked = UI::Button(Icons::Times + "##" + i);
        AddSimpleTooltip("Unload ghost");
        if (clicked) {
            auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
            if (ps is null) throw("null playground script");
            auto mgr = Get(GetApp());
            auto id_ = GetInstanceIdAtIx(mgr, i);
            Update_ML_SetGhostUnloaded(NadeoServices::LoginToAccountId(mgr.Ghosts[i].GhostModel.GhostLogin));
            log_info("unloading ghost with instance id: " + id_);
            ps.GhostMgr.Ghost_Remove(MwId(id_));
            int ix = saving.Find(id_);
            if (ix >= 0) saving.RemoveAt(ix);
        }
    }
    void OnMapChange() override {
        saving = {};
    }
    void SaveGhost(ref@ ghostRef) {
        auto gm = cast<CGameCtnGhost>(ghostRef);
        if (gm is null) throw("null ghostRef");
        auto fileName = Text::Join({ gm.GhostNickname, gm.Validate_ChallengeUid.GetName(), tostring(Time::Stamp) }, "_") + ".ghost.gbx";
        auto gs = CGameGhostScript();
        Dev::SetOffset(gs, 0x18, uint(-1));
        Dev::SetOffset(gs, 0x1C, uint(0));
        Dev::SetOffset(gs, 0x20, Dev::ForceCast<uint64>(gm).Get());
        Dev::SetOffset(gs, 0x28, uint64(0));
        Dev::SetOffset(gs, 0x30, uint64(0));
        if (gs is null) {
            NotifyWarning("Failed to create CGameGhostScript");
            return;
        }
        GetApp().Network.ClientManiaAppPlayground.DataFileMgr.Ghost_Upload(HTTP_BASE_URL + "save_ghost/" + fileName, gs, "");
        yield(10);
        if (gs !is null) {
            Dev::SetOffset(gs, 0x20, uint64(0));
            gs.MwAddRef();
            gs.MwRelease();
        }
        auto login = gm.GhostLogin;
        auto wsid = NadeoServices::LoginToAccountId(login);
        auto stamp = Time::Stamp;
        auto j = Json::Object();
        j['wsid'] = wsid;
        j['uid'] = gm.Validate_ChallengeUid.GetName();
        j['time'] = gm.RaceTime;
        j['timestamp'] = stamp;
        j['date'] = Time::FormatString("%Y-%m-%d", stamp);
        j['fileName'] = fileName;
        j['replayUrl'] = GetGhostLocalURL(fileName);
        j['key'] = fileName;
        j['name'] = gm.GhostNickname;
        AddLogin(wsid, login, NadeoServices::GetDisplayNameAsync(wsid));
        Ghosts[fileName] = GhostsArr.Length;
        GhostsArr.InsertLast(j);
        IO::File f(INDEX_GHOSTS_FILE, IO::FileMode::Append);
        f.WriteLine(Json::Write(j));
        f.Close();
        g_Saved.ClearLocalCache();
    }
    void ShowInputs(CGameCtnGhost@ g, GhostInputsSource source = GhostInputsSource::ClipManager, ClearTask@ devTask = null) {
        inputsGen++;
        @inputsLoader = null;
        showInputsWindow = true;
        try {
            @inputsLoader = GhostInputsLoader(g, inputsGen, this, source);
            if (devTask !is null) @inputsLoader.devTask = devTask;
            startnew(CoroutineFunc(inputsLoader.Run));
        } catch {
            showInputsWindow = false;
            if (devTask !is null) devTask.Release();
            NotifyWarning("Failed to read ghost inputs: " + getExceptionInfo());
        }
    }
    void StartWatchGhostsLoopLoop() {
        startnew(CoroutineFunc(this.WatchGhostsToLoopThem));
    }
    void WatchGhostsToLoopThem() {
        if (watchLoopActive) return;
        watchLoopActive = true;
        while (IsSpectatingGhost() && watchLoopActive) {
            while (IsSpectatingGhost() && int(GetApp().PlaygroundScript.Now) < (int(lastSpectatedGhostRaceTime) + lastSetStartTime + 60 - 10)) yield();
            if (!IsSpectatingGhost()) break;
            try {
                if (scrubberMgr !is null && !scrubberMgr.IsPaused && !scrubberMgr.isScrubbing) {
                    if (!scrubberMgr.IsStdPlayback) {
                        scrubberMgr.DoUnpause();
                        trace('DoPause soon because !IsStdPlayback');
                        startnew(CoroutineFunc(scrubberMgr.DoPause));
                        startnew(SetEngineSoundVolumeDB, S_EngineSoundsDB);
                    }
                    scrubberMgr.SetProgress(0.001);
                }
            } catch { }
            yield();
        }
        watchLoopActive = false;
        g_BlockNextGhostsSetTimeAny = false;
    }
}
class ScrubberDebugTab : Tab {
    ScrubberDebugTab() {
        super("[D] Scrubber");
    }
    void DrawInner() override {
        auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
        UI::Columns(2);
        DrawValLabel(tostring(scrubberMgr.mode), "scrubberMgr.mode");
        DrawValLabel(scrubberMgr.pauseAt, "scrubberMgr.pauseAt");
        DrawValLabel(scrubberMgr.playbackSpeed, "scrubberMgr.playbackSpeed");
        DrawValLabel(scrubberMgr.subSecondOffset, "scrubberMgr.subSecondOffset");
        DrawValLabel(scrubberMgr.unpausedFlag, "scrubberMgr.unpausedFlag");
        DrawValLabel(lastSpectatedGhostRaceTime, "lastSpectatedGhostRaceTime");
        DrawValLabel(lastLoadedGhostRaceTime, "lastLoadedGhostRaceTime");
        DrawValLabel(lastDraw_StartTime, "lastDraw_StartTime");
        if (ps !is null) DrawValLabel(ps.Now, "ps.Now");
        UI::Columns(1);
    }
}
class ScrubberMgr {
    PlaybackSpeeds _pbSpeed                 = PlaybackSpeeds::x1;
    bool           isScrubbing              = false;
    bool           isScrubbingShouldUnpause = false;
    ScrubberMode   mode                     = ScrubberMode::Playback;
    double         pauseAt                  = 0;
    float          playbackSpeed            = 1.0;
    float          subSecondOffset          = 0.0;
    bool           unpausedFlag             = true;
    bool get_IsCustPlayback() {
        return mode == ScrubberMode::CustomSpeed || playbackSpeed != 1.0;
    }
    bool get_IsPaused() {
        return mode == ScrubberMode::Paused;
    }
    bool get_IsStdPlayback() {
        return mode == ScrubberMode::Playback;
    }
    ScrubberMgr() {
        startnew(CoroutineFunc(this.InitScrubberMgr));
    }
    void CyclePlaybackSpeed(bool backwards = false) {
        _pbSpeed = PlaybackSpeeds((int(_pbSpeed) + int(PlaybackSpeeds::LAST) + (backwards ? -1 : 1)) % int(PlaybackSpeeds::LAST));
        UpdatePlaybackSpeed();
    }
    void DoPause() {
        log_debug("DoPause");
        auto mgr = Get(GetApp());
        if (mgr is null) return;
        PauseClipPlayers(mgr, pauseAt / 1000.);
        unpausedFlag = false;
    }
    void DoUnpause() {
        log_debug("DoUnpause");
        auto mgr = Get(GetApp());
        if (mgr is null) return;
        float currTime = pauseAt / 1000.;
        float totalTime = float(GetMaxGhostDuration(mgr)) / 1000.;
        SetGhostClipPlayerUnpaused(GetMainClipPlayer(mgr), currTime, totalTime);
        SetGhostClipPlayerUnpaused(GetPBClipPlayer(mgr), currTime, totalTime);
        unpausedFlag = true;
    }
    void ForceUnpause() {
        if (IsPaused) TogglePause(pauseAt);
    }
    void InitScrubberMgr() {
        auto ps = GetApp().PlaygroundScript;
        if (ps is null) return;
        auto mgr = Get(GetApp());
        if (mgr is null) return;
        auto lastGhostStartTime = GetCurrentGhostTime(mgr);
        if (lastGhostStartTime > 0) pauseAt = ps.Now - lastGhostStartTime;
        log_debug("ScubberMgr init pauseAt: " + pauseAt);
    }
    void ResetAll() {
        lastSetGhostOffset = 0;
        pauseAt = 0;
        isScrubbing = false;
        isScrubbingShouldUnpause = false;
        _pbSpeed = PlaybackSpeeds::x1;
        SetPlaybackSpeed(1.0, true);
        if (IsPaused) TogglePause(0);
        ForceUnpause();
        SetProgress(-1);
        DoUnpause();
        MP_Set338Pattern1.Unapply();
        MP_Set338Pattern2.Unapply();
        kinematicsControlPatch.Unapply();
        Hook_CameraUpdatePos.Unapply();
    }
    void ScrubWatcher() {
        while (UI::IsMouseDown(UI::MouseButton::Left)) yield();
        if (isScrubbingShouldUnpause) DoUnpause();
        isScrubbing = false;
    }
    void SetPaused(double pgGhostProgTime, bool setMode = false) {
        log_debug("SetPaused: " + pgGhostProgTime);
        pauseAt = pgGhostProgTime;
        if (setMode) {
            mode = ScrubberMode::Paused;
            DoPause();
        }
    }
    void SetPlayback() {
        _pbSpeed = PlaybackSpeeds::x1;
        UpdatePlaybackSpeed();
    }
    void SetPlaybackSpeed(float custSpeed, bool setMode = false) {
        playbackSpeed = custSpeed;
        if (setMode) {
            bool wasPlayback = IsStdPlayback;
            mode = custSpeed == 1.0 ? ScrubberMode::Playback : ScrubberMode::CustomSpeed;
            if (wasPlayback != IsStdPlayback) {
                if (wasPlayback) DoPause();
                else DoUnpause();
            }
        }
    }
    void SetProgress(double setProg, bool allowEasing = false) {
        auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
        allowEasing = allowEasing && float(maxTime) < 240. * 1000.;
        if (allowEasing && S_ApplyScrubEasing && !UI::IsKeyDown(UI::Key::LeftCtrl)) {
            auto diff = setProg - pauseAt;
            pauseAt = (diff < 0.0 ? -diff : diff) > 0.01 ? (setProg + (pauseAt - setProg) * Math::Clamp(Math::Exp(S_ScrubEasingDecay * (setProg <= 0.0 ? 4.0 : 1.0) * g_DT_sec * -1.0), 0.0, 1.0)) : setProg;
        } else pauseAt = setProg;
        auto newStartTime = setProg >= 0.0 ? ps.Now - pauseAt : -1.0;
        if (pauseAt < 0.0) pauseAt = 0.0;
        if (ps !is null) Call_Ghosts_SetStartTime(ps, int(newStartTime));
        if (!IsStdPlayback || !unpausedFlag) {
            log_debug("pause via setprog: " + IsStdPlayback + ", " + unpausedFlag);
            auto mgr = Get(GetApp());
            if (mgr !is null) PauseClipPlayers(mgr, pauseAt / 1000.);
            else log_debug("ScrubberMgr::SetProgress: mgr is null !?");
        }
        subSecondOffset = pauseAt > 0 ? pauseAt - Math::Floor(pauseAt) : Math::Ceil(pauseAt) - pauseAt;
    }
    void StartScrubWatcher() {
        isScrubbing = true;
        isScrubbingShouldUnpause = IsStdPlayback;
        if (isScrubbingShouldUnpause) DoPause();
        startnew(CoroutineFunc(this.ScrubWatcher));
    }
    void TogglePause(double setProg) {
        trace("TogglePause: " + setProg);
        pauseAt = setProg;
        if (IsPaused) {
            mode = playbackSpeed == 1.0 ? ScrubberMode::Playback : ScrubberMode::CustomSpeed;
            DoUnpause();
            if (!IsStdPlayback) unpausedFlag = false;
        } else SetPaused(setProg, true);
    }
    void Update() {
        auto app = cast<CTrackMania>(GetApp());
        auto ps = cast<CSmArenaRulesMode>(app.PlaygroundScript);
        if (ps is null) return;
        if (app.ActiveMenus.Length > 0) {
            auto currFrame = app.ActiveMenus[app.ActiveMenus.Length - 1].CurrentFrame;
            if (currFrame !is null && currFrame.IdName == "DialogConfirmClose") ResetAll();
        }
        bool isSpectating = IsSpectatingGhost();
        if (isSpectating && S_SpecCamera != ScrubberSpecCamera::None) {
            if (S_SpecCamera < 0x12 || 0x15 < S_SpecCamera) throw("Invalid active cam: range is 0x12 - 0x14 inclusive");
            auto gc = Dev::GetOffsetNod(GetApp(), O_APP_GAMECAM);
            if (gc !is null) {
                auto ac = Dev::GetOffsetUint32(gc, 0x1a8);
                if (0 < ac && ac < 0x2E) Dev::SetOffset(gc, 0x1a8, uint(S_SpecCamera));
                else warn_every_60_s("Active cam value on GameCamera struct seems wrong: " + Text::Format("0x%08x", ac));
            }
        }
        if (!isSpectating) {
            lastSetForcedCamera = 1;
            lastSpectatedGhostInstanceId.Value = uint(-1);
        }
        auto newStartTime = ps.Now - int(pauseAt);
        if (isSpectating) kinematicsControlPatch.Apply();
        else kinematicsControlPatch.Unapply();
        if (isSpectating) {
            auto currDur = ps.Now - newStartTime;
            if (currDur > 0 && app.GameScene !is null) Dev::SetOffset(app.GameScene, GetOffset("ISceneVis", "ScenePhy") - 0xC, currDur);
        }
        Hook_CameraUpdatePos.SetAppliedSoon(isSpectating);
        if (pauseAt > 50.0 && (IsPaused || !unpausedFlag)) {
            MP_Set338Pattern1.Apply();
            MP_Set338Pattern2.Apply();
        } else {
            MP_Set338Pattern1.Unapply();
            MP_Set338Pattern2.Unapply();
        }
        if (IsPaused || isScrubbing) Call_Ghosts_SetStartTime(ps, newStartTime);
        else if (!unpausedFlag && !isScrubbing && IsCustPlayback) {
            auto td = AdvanceClipPlayersByDelta(Get(app), playbackSpeed);
            if (td.x < 0) {
                pauseAt = 0.0;
                DoPause();
                log_debug("td.x < 0: setting pause to ps.Now: " + pauseAt);
            } else {
                pauseAt = double(td.x) * 1000.;
                subSecondOffset = pauseAt - Math::Floor(pauseAt);
                log_debug("td.x >= 0: setting pause to: " + pauseAt);
            }
            Call_Ghosts_SetStartTime(ps, newStartTime);
        } else if (lastGhostsStartOrSpawnTime > 0 && lastSetStartTime > 0) pauseAt = ps.Now - Math::Min(ps.Now, lastGhostsStartOrSpawnTime);
    }
    void UpdatePlaybackSpeed() {
        switch (_pbSpeed) {
            case PlaybackSpeeds::x2: SetPlaybackSpeed(2.0, !IsPaused); break;
            case PlaybackSpeeds::x4: SetPlaybackSpeed(4.0, !IsPaused); break;
            case PlaybackSpeeds::x0_01: SetPlaybackSpeed(0.01, !IsPaused); break;
            case PlaybackSpeeds::x0_1: SetPlaybackSpeed(0.1, !IsPaused); break;
            case PlaybackSpeeds::x0_3: SetPlaybackSpeed(0.3, !IsPaused); break;
            case PlaybackSpeeds::x0_5: SetPlaybackSpeed(0.5, !IsPaused); break;
            case PlaybackSpeeds::x0_7: SetPlaybackSpeed(0.7, !IsPaused); break;
            case PlaybackSpeeds::x1: SetPlaybackSpeed(1.0, !IsPaused); break;
            case PlaybackSpeeds::nx2: SetPlaybackSpeed(-2.0, !IsPaused); break;
            case PlaybackSpeeds::nx0_01: SetPlaybackSpeed(-0.01, !IsPaused); break;
            case PlaybackSpeeds::nx0_1: SetPlaybackSpeed(-0.1, !IsPaused); break;
            case PlaybackSpeeds::nx0_5: SetPlaybackSpeed(-0.5, !IsPaused); break;
            case PlaybackSpeeds::nx1: SetPlaybackSpeed(-1.0, !IsPaused); break;
            default: SetPlaybackSpeed(1.0, !IsPaused);
        }
    }
}
class SpectateHook : MLHook::HookMLEventsByType {
    SpectateHook() {
        super("TMGame_Record_Spectate");
    }
    void OnEvent(MLHook::PendingEvent@ event) override {
        print("TMGame_Record_Spectate: " + event.data[0]);
        startnew(CoroutineFuncUserdata(this.AfterSpectate), event);
    }
    void AfterSpectate(ref@ r) {
        if (g_SaveGhostTab is null) warn("AfterSpectate got null g_SaveGhostTab?!");
        else g_SaveGhostTab.StartWatchGhostsLoopLoop();
    }
}
class Tab {
    string Name;
    Tab(const string&in name) {
        Name = name;
    }
    void Draw() {
        if (!UI::BeginTabItem(Name)) return;
        UI::BeginChild("tab-child-" + Name);
        DrawInner();
        UI::EndChild();
        UI::EndTabItem();
    }
    void DrawInner() {
        throw("overload me");
    }
    void OnMapChange() { }
}
class TmInputChange : Ghosts_PP::IInputChange {
    int tick;
    uint64 states;
    uint16 mouseAccuX;
    uint16 mouseAccuY;
    int8 steer;
    bool gas;
    bool brake;
    bool horn;
    uint8 characterStates;
    TmInputChange(int tick, uint64 states, uint16 mouseAccuX, uint16 mouseAccuY, int8 steer, bool gas, bool brake, bool horn, uint8 characterStates) {
        this.tick = tick;
        this.states = states;
        this.mouseAccuX = mouseAccuX;
        this.mouseAccuY = mouseAccuY;
        this.steer = steer;
        this.gas = gas;
        this.brake = brake;
        this.horn = horn;
        this.characterStates = characterStates;
    }
    int32 get_Tick() { return tick; }
    uint64 get_States() { return states; }
    uint16 get_MouseAccuX() { return mouseAccuX; }
    uint16 get_MouseAccuY() { return mouseAccuY; }
    int16 get_MouseX() { return int16(mouseAccuX); }
    int16 get_MouseY() { return int16(mouseAccuY); }
    int8 get_Steer() { return steer; }
    bool get_Gas() { return gas; }
    bool get_Brake() { return brake; }
    bool get_Horn() { return horn; }
    uint8 get_CharacterStates() { return characterStates; }
    float get_SteerF() { return float(steer) / 127.0f; }
    float get_GasF() { return gas ? 1.0f : 0.0f; }
    float get_BrakeF() { return brake ? 1.0f : 0.0f; }
    float get_CharF0() { return _TernaryToFloat(characterStates & 3); }
    float get_CharF1() { return _TernaryToFloat((characterStates >> 2) & 3); }
    float get_CharF2() { return _TernaryToFloat((characterStates >> 4) & 3); }
    float get_CharF3() { return _TernaryToFloat((characterStates >> 6) & 3); }
    int64 get_Time() { return tick * 10; }
    uint get_InputType() { return uint(states) & 0xF; }
    bool get_FreeLook() { return (states & (1 << 4)) != 0; }
    bool get_StrafeLeft() { return (states & (1 << 7)) != 0; }
    bool get_Hop() { return (states & (1 << 10)) != 0; }
    bool get_GiveUp() { return (states & (1 << 11)) != 0; }
    bool get_ActionSlot1() { return (states & (1 << 12)) != 0; }
    bool get_ActionSlot2() { return (states & (1 << 13)) != 0; }
    bool get_ActionSlot3() { return (states & (1 << 14)) != 0; }
    bool get_ActionSlot4() { return (states & (1 << 15)) != 0; }
    bool get_ActionSlot5() { return (states & (1 << 16)) != 0; }
    bool get_ActionSlot6() { return (states & (1 << 17)) != 0; }
    bool get_ActionSlot7() { return (states & (1 << 18)) != 0; }
    bool get_ActionSlot8() { return (states & (1 << 19)) != 0; }
    bool get_ActionSlot9() { return (states & (1 << 20)) != 0; }
    bool get_ActionSlot0() { return (states & (1 << 21)) != 0; }
    bool get_RearView() { return (states & (1 << 24)) != 0; }
    bool get_Respawn() { return (states & (uint64(1) << 31)) != 0; }
    bool get_SecondaryRespawn() { return (states & (uint64(1) << 33)) != 0; }
    bool get_ActionLatch() { return SecondaryRespawn; }
    float _TernaryToFloat(uint code) {
        if (code == 1) return 1.0f;
        if (code == 3) return -1.0f;
        return 0.0f;
    }
    string _repr;
    string ToString() {
        if (_repr.Length == 0) {
            _repr = "TmInputChange(tick=" + tick + ", time="+Time::Format(Time)+", states=" + states + ", mouseAccuX=" + mouseAccuX + ", mouseAccuY=" + mouseAccuY;
            _repr += ", steer=" + steer + ", gas=" + gas + ", brake=" + brake + ", horn=" + horn + ", freeLook=" + FreeLook;
            _repr += ", as1=" + ActionSlot1 + ", as2=" + ActionSlot2 + ", as3=" + ActionSlot3 + ", as4=" + ActionSlot4 + ", as5=" + ActionSlot5 + ", as6=" + ActionSlot6 + ", as7=" + ActionSlot7 + ", as8=" + ActionSlot8 + ", as9=" + ActionSlot9 + ", as0=" + ActionSlot0;
            _repr += ", respawn=" + Respawn + ", secondaryRespawn=" + SecondaryRespawn + ")";
        }
        return _repr;
    }
}
class ToggleHook : MLHook::HookMLEventsByType {
    dictionary debounceToggles;
    ToggleHook() {
        super("TMGame_Record_ToggleGhost");
        Meta::StartWithRunContext(Meta::RunContext::BeforeScripts, CoroutineFunc(this.ClearDebounce));
    }
    void ClearDebounce() {
        while (true) {
            yield();
            debounceToggles.DeleteAll();
        }
    }
    void OnEvent(MLHook::PendingEvent@ event) override {
        log_debug('got event: ' + event.type);
        if (!event.type.EndsWith("PB")) startnew(CoroutineFuncUserdataString(OnToggleGhost), event.data[0]);
    }
    void OnToggleGhost(const string&in wsid) {
        if (debounceToggles.Exists(wsid)) return;
        debounceToggles[wsid] = true;
        auto mgr = Get(GetApp());
        if (mgr is null) return;
        if (!ghostWsidsLoaded.Exists(wsid)) {
            yield();
            startnew(Update_ML_SyncAll);
            return;
        }
        log_debug("DEBUG on toggle ghost: " + wsid);
        int bestTime = -1;
        int[] bestIds;
        string login = NadeoServices::AccountIdToLogin(wsid);
        for (uint i = 0; i < mgr.Ghosts.Length; i++) {
            if (mgr.Ghosts[i].GhostModel.GhostLogin != login) continue;
            if (bestTime < 0 || int(mgr.Ghosts[i].GhostModel.RaceTime) < bestTime) {
                bestIds.RemoveRange(0, bestIds.Length);
                bestIds.InsertLast(GetInstanceIdAtIx(mgr, i));
            } else if (int(mgr.Ghosts[i].GhostModel.RaceTime) == bestTime) bestIds.InsertLast(GetInstanceIdAtIx(mgr, i));
        }
        auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
        for (int i = bestIds.Length - 1; i >= 0; i--) ps.GhostMgr.Ghost_Remove(bestIds[i]);
        Update_ML_SetGhostUnloaded(wsid);
        yield();
        startnew(Update_ML_SyncAll);
    }
}
class UrlTab : Tab {
    bool   loading = false;
    string m_URL;
    UrlTab() {
        super("URL");
    }
    void DrawInner() override {
        UI::BeginDisabled(loading);
        bool pEnter;
        m_URL = UI::InputText("URL", m_URL, pEnter, UI::InputTextFlags::EnterReturnsTrue);
        UI::SameLine();
        if (UI::Button("Load##url") || pEnter) startnew(CoroutineFunc(this.LoadURL));
        UI::EndDisabled();
    }
    void LoadURL() {
        loading = true;
        string url = m_URL;
        log_info("Loading ghost from URL: " + url);
        LoadGhostFromUrl(url, url);
        m_URL = "";
        loading = false;
    }
    void OnMapChange() override {
        m_URL = "";
    }
}
void Main() {
    if (!Meta::GetPluginFromID("MLHook").Enabled) NotifyError("MLHook is disabled. Please enable it (toggle it on). Ghosts++ will not work otherwise.");
    trace('ghosts++ checking permissions');
    permissionsOkay = Permissions::ViewRecords() && Permissions::PlayRecords();
    if (!permissionsOkay) {
        NotifyWarning("Your edition of the game does not support playing against record ghosts.\n\nThis plugin won't work, sorry :(.");
        while (true) sleep(10000);
    }
    trace('checked permissions');
    if (!GameVersionSafe) {
        TmGameVersion = GetApp().SystemPlatform.ExeVersion;
        if (!(KnownSafe = GameVersionSafe = KnownSafeVersions.Find(TmGameVersion) > -1)) {
            bool fromOpenplanet = GetStatusFromOpenplanet();
            trace("Got GameVersionSafe status: " + fromOpenplanet);
            if (!(GameVersionSafe = GameVersionSafe || fromOpenplanet || TmGameVersion == S_SavedOkayGameVersion)) NotifyWarning("This plugin has not been verified to work properly with this game version (" + TmGameVersion + "), therefore it's currently disabled.\n\nThere's nothing you need to do - checking new game updates is a manual process done by the developer that avoids crashing your game.\n\nTo use the plugin anyway, check the last tab of its settings.", 20000);
        }
    }
    if (!KnownSafe) while (!GameVersionSafe || GetApp().RootMap !is null) yield();
    Meta::StartWithRunContext(Meta::RunContext::BeforeScripts, Loop_BeforeScripts);
    startnew(MapCoro);
    startnew(ClearTaskCoro);
    Dev::InterceptProc("CSmArenaRulesMode", "Ghosts_SetStartTime", _Ghosts_SetStartTime);
    Dev::InterceptProc("CSmArenaRulesMode", "SpawnPlayer", _SpawnPlayer);
    Dev::InterceptProc("CSmArenaRulesMode", "RespawnPlayer", _RespawnPlayer);
    Dev::InterceptProc("CGameGhostMgrScript", "Ghost_Add", _Ghost_Add);
    Dev::InterceptProc("CGameGhostMgrScript", "Ghost_AddWaypointSynced", _Ghost_AddWaypointSynced);
    Dev::InterceptProc("CGameGhostMgrScript", "Ghost_Remove", _Ghost_Remove);
    Dev::InterceptProc("CGameGhostMgrScript", "Ghost_RemoveAll", _Ghost_RemoveAll);
    Dev::InterceptProc("CGamePlaygroundUIConfig", "Spectator_SetForcedTarget_Ghost", _Spectator_SetForcedTarget_Ghost);
    Dev::InterceptProc("CGameScriptHandlerPlaygroundInterface", "CloseInGameMenu", _CGSHPI_CloseInGameMenu);
    startnew(InitGP);
    @g_fontStd = UI::LoadFont("DroidSans.ttf", 16.);
    @g_fontBold = UI::LoadFont("DroidSans-bold.ttf");
    @g_fontLarge = UI::LoadFont("DroidSans.ttf", 20.);
    @g_fontLarger = UI::LoadFont("DroidSans.ttf", 26.);
    @g_fontMono = UI::LoadFont("DroidSansMono.ttf", 16.);
    startnew(OnUpdatedGpsScrubbingSetting);
    if (GetApp().PlaygroundScript !is null) {
        trace('in playground! getting current values');
        SetCurrentGhostValues();
        if (IsSpectatingGhost()) {
            trace("starting watch loop on init because we're spectating a ghost");
            g_SaveGhostTab.StartWatchGhostsLoopLoop();
        }
        @g_GhostFinder = GhostFinder();
    }
    Meta::StartWithRunContext(Meta::RunContext::AfterMainLoop, ForceGhostAlphaLoop);
}
void OnDestroyed() {
    MP_Set338Pattern1.Unapply();
    MP_Set338Pattern2.Unapply();
    kinematicsControlPatch.Unapply();
    Hook_CameraUpdatePos.Stop();
    Unload();
}
void OnDisabled() {
    Unload();
}
void OnEnabled() {
    _OnEnabledOrStart();
}
void OnMouseWheel(int x, int y) {
    pendingScroll = vec2(x, y);
}
void OnSettingsChanged() {
    OnUpdatedGpsScrubbingSetting();
}
void Render() {
    if (!GameVersionSafe || !permissionsOkay || !g_Initialized || !S_EnableInEditor && GetApp().Editor !is null) return;
    if (S_DrawLetterboxBars) {
        if (lbAnimMgr is null) @lbAnimMgr = AnimMgr(false, 250.);
        if (lbAnimMgr.Update(IsSpectatingGhost())) {
            float screenH = Display::GetHeight();
            float screenW = Display::GetWidth();
            float lbHeight = 0.1 * screenH;
            nvg::Reset();
            nvg::BeginPath();
            nvg::FillColor(vec4(0, 0, 0, 1));
            nvg::Rect(vec2(0, Math::Lerp(-lbHeight, 0, lbAnimMgr.animOut)), vec2(screenW, lbHeight));
            nvg::Fill();
            nvg::ClosePath();
            nvg::BeginPath();
            nvg::FillColor(vec4(0, 0, 0, 1));
            nvg::Rect(vec2(0, Math::Lerp(screenH, screenH - lbHeight, lbAnimMgr.animOut)), vec2(screenW, lbHeight));
            nvg::Fill();
            nvg::ClosePath();
            nvg::BeginPath();
            nvg::Rect(vec2(-100), vec2(0));
            nvg::ClosePath();
        }
    }
    DrawScrubber();
    if (LoadingGhosts_Loading > 0) {
        lastRenderLoadingInProg = Time::Now;
        lastRenderLoadingCounts = nat3(LoadingGhosts_NbDone, LoadingGhosts_NbTotal, LoadingGhosts_NbError);
    }
    if (LoadingGhosts_Loading <= 0 && Time::Now > lastRenderLoadingInProg + 500) return;
    auto screen = Display::GetSize();
    auto _loadingStr = "Loading: " + lastRenderLoadingCounts.x + " / " + lastRenderLoadingCounts.y;
    if (lastRenderLoadingCounts.z > 0) _loadingStr += " (Failed: " + lastRenderLoadingCounts.z + ")";
    float fs = 0.03 * screen.y;
    nvg::Reset();
    nvg::BeginPath();
    nvg::FontFace(g_NvgFontBold);
    nvg::FontSize(fs);
    nvg::TextAlign(nvg::Align::Center | nvg::Align::Middle);
    auto pos = screen * vec2(.5, .2);
    nvg::FillColor(vec4(1));
    for (float i = 0; i < 32; i++) {
        float angle = Math::PI * float(i) / 16;
        vec2 offs = vec2(Math::Sin(angle), Math::Cos(angle)) * fs / 10.;
        nvg::Text(pos + offs, _loadingStr);
    }
    nvg::FillColor(vec4(1));
    nvg::Text(pos, _loadingStr);
}
void RenderEarly() {
    pendingScroll = vec2();
    if (!g_ShowUnlockTimerPrompt) return;
    auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
    if (IsTimerUnlocked(ps)) {
        g_ShowUnlockTimerPrompt = false;
        return;
    }
    if (UI::Begin("G++ Timeline Unlock", g_ShowUnlockTimerPrompt)) {
        UI::TextWrapped("You can unlock the timeline to skip forward in a ghost. \\$f80Experimental.\n\n\\$iNote: The button is disabled while you are driving. Spectate a ghost to enable the unlock button.\n");
        if (IsTimerUnlocked(ps)) {
            if (UI::Button("Close Window")) g_ShowUnlockTimerPrompt = false;
        } else if (DrawUnlockTimelineButton(ps)) g_ShowUnlockTimerPrompt = false;
        UI::Separator();
        S_SuppressUnlockTimelinePrompt = UI::Checkbox("Don't remind me again?", S_SuppressUnlockTimelinePrompt);
    }
    UI::End();
}
void RenderInterface() {
    if (!GameVersionSafe || !permissionsOkay || !g_Initialized || !S_ShowWindow || !S_EnableInEditor && GetApp().Editor !is null || GetApp().PlaygroundScript is null) return;
    if (!hasDoneInit) startnew(Initialize);
    UI::SetNextWindowSize(600, 300, UI::Cond::FirstUseEver);
    if (UI::Begin("\\$dd5" + Icons::HandPointerO + "\\$z " + PluginName, S_ShowWindow)) {
        if (GetApp().PlaygroundScript is null) {
            UI::Text("Please load a map in Solo mode");
#if SIG_DEVELOPER
            UI::BeginTabBar("save or load ghosts");
            g_DebugTab.Draw();
            g_ScrubDebug.Draw();
            g_DebugClips.Draw();
            g_DebugCacheTab.Draw();
            g_DebugLaunchedPbGhostTab.Draw();
            g_Favorites.Draw();
            g_Players.Draw();
            UI::EndTabBar();
#endif
        } else if (!(hasDoneInit && !isLoading)) UI::Text("Loading...");
        else {
            if (UI::BeginChild("main-rhs")) {
                UI::BeginTabBar("save or load ghosts");
                g_SaveGhostTab.Draw();
                g_LoadGhostTab.Draw();
#if SIG_DEVELOPER
                g_DebugTab.Draw();
                g_ScrubDebug.Draw();
                g_DebugClips.Draw();
                g_DebugCacheTab.Draw();
                g_DebugLaunchedPbGhostTab.Draw();
#endif
                UI::EndTabBar();
            }
            UI::EndChild();
        }
    }
    UI::End();
}
void RenderMenu() {
    if (GameVersionSafe && permissionsOkay && g_Initialized && UI::MenuItem("\\$888" + Icons::HandPointerO + "\\$z " + PluginName, "", S_ShowWindow)) S_ShowWindow = !S_ShowWindow;
}
void Update(float dt) {
    g_DT_sec = (g_DT = dt) * 0.001;
}
[SettingsTab name="Game Version Check" icon="ExclamationTriangle" order=99]
void OverrideGameSafetyCheck_Settings() {
    UI::Text("Game version safe? " + tostring(GameVersionSafe));
    UI::Text("Check request started: " + tostring(requestStarted));
    UI::Text("Check request ended: " + tostring(requestEnded));
    if (!GameVersionSafe) {
        if (UI::Button("Disable safety features and run anyway")) GameVersionSafe = true;
        UI::SetItemTooltip("Temporary. Lasts until you restart the game.");
        if (UI::Button("Disable safety features and run and remember game version")) {
            GameVersionSafe = true;
            S_SavedOkayGameVersion = TmGameVersion;
        }
        UI::SetItemTooltip("Permanent. Lasts until the game is updated.");
    }
    if (GameVersionSafe && S_SavedOkayGameVersion == TmGameVersion && UI::Button("Forget remembered game version")) {
        S_SavedOkayGameVersion = "";
        NotifyWarning("Reload plugin!");
    }
}
void _CheckForNameToAddSoon(ref@ r) {
    auto args = cast<string[]>(r);
    string name = args[0];
    uint time = Text::ParseUInt(args[1]);
    auto mgr = Get(GetApp());
    if (mgr is null) return;
    for (uint i = 0; i < mgr.Ghosts.Length; i++) {
        auto g = mgr.Ghosts[i].GhostModel;
        if (string(g.GhostNickname) == name && g.RaceTime == time) {
            AddLogin(NadeoServices::LoginToAccountId(g.GhostLogin), g.GhostLogin, name);
            break;
        }
    }
}
void _LoadGhostsNear(ref@ r) {
    auto args = cast<uint[]>(r);
    if (g_GhostFinder is null) return;
    Json::Value@[] found;
    auto path = '/map/' + g_GhostFinder.uid + '/' + args[0] + '/refresh';
    AssertGoodPath(path);
    auto url = "https://map-monitor.xk.io" + path;
    log_trace("[CallMapMonitorApiPath] Requesting: " + url);
    Net::HttpRequest@ req = Net::HttpGet(url);
    while (!req.Finished()) yield();
    auto resp = req.Json();
    if (resp.GetType() != Json::Type::Object || resp['tops'].GetType() != Json::Type::Array || resp['tops'].Length == 0 || resp['tops'][0].GetType() != Json::Type::Object || resp['tops'][0]['top'].GetType() != Json::Type::Array) NotifyWarning('Failed to find ghosts around ' + Time::Format(args[0]));
    else {
        auto recs = resp['tops'][0]['top'];
        log_debug('SearchForRanks found: ' + Json::Write(recs));
        for (uint i = 0; i < recs.Length; i++) {
            auto accountId = string(recs[i]['accountId']);
            recs[i]['time'] = int(recs[i]['score']);
            recs[i]['login'] = NadeoServices::AccountIdToLogin(accountId);
            recs[i]['name'] = NadeoServices::GetDisplayNameAsync(accountId);
            if (recs[i]['accountId'] == "07386a4c-f744-40f6-82a6-7b8a037f3500") continue;
            found.InsertLast(recs[i]);
        }
    }
    string[] wsids;
    for (uint i = 0; i < found.Length; i++) if (!IsGhostLoaded(found[i])) wsids.InsertLast(found[i]['accountId']);
    log_trace('FindAroundTime (' + args[0] + ', ' + args[1] + '): ' + Text::Join(wsids, ", "));
    for (int i = 0; i < Math::Min(wsids.Length, args[1]); i++) SendEvent_TMGame_Record_Toggle(wsids[i]);
    isLoadingGhosts = false;
}
void _LoadingDoneCoro() {
    yield();
    LoadingGhosts_Loading--;
    if (LoadingGhosts_Loading == 0) {
        LoadingGhosts_NbDone = 0;
        LoadingGhosts_NbError = 0;
        LoadingGhosts_NbTotal = 0;
    } else if (LoadingGhosts_Loading < 0) warn_every_60_s('calculated negative number of ghost loading coros!');
}
void _OnEnabledOrStart() {
    trace('registering callback & hook');
    MLHook::RegisterPlaygroundMLExecutionPointCallback(ML_PG_Callback);
    MLHook::RegisterMLHook(resetHook, "RaceMenuEvent_NextMap", true);
    MLHook::RegisterMLHook(resetHook, "RaceMenuEvent_Exit", true);
    SetCurrentGhostValues();
    if (IsSpectatingGhost()) g_SaveGhostTab.StartWatchGhostsLoopLoop();
}
void _SetActiveClip(CGameCtnMediaClip@ clip) {
    if (clip is _activeClip) return;
    if (_activeClip !is null) _activeClip.MwRelease();
    @_activeClip = clip;
    if (_activeClip !is null) _activeClip.MwAddRef();
    _lastActiveClipWasGPS = CanFindGPSInClip(_activeClip, true);
    _activeClipDuration = Clip_GetDuration(_activeClip);
}
void AddLogin(const string&in wsid, const string&in login, string _name) {
    Json::Value@ j;
    if (_name.Contains(" #")) _name = _name.Split(" ")[0];
    if (LoginNames.Exists(login + _name)) return;
    if (Logins.Exists(login)) {
        @j = GetLogin(login);
        j['names'][_name] = 1;
    } else {
        @j = Json::Object();
        j['names'] = Json::Object();
        j['names'][_name] = 1;
        j['wsid'] = wsid;
        j['key'] = login;
        Logins[login] = LoginsArr.Length;
        LoginsArr.InsertLast(j);
    }
    LoginNames[login + _name] = true;
    IO::File f(CACHE_LOGINS_FILE, IO::FileMode::Append);
    f.WriteLine(Json::Write(j));
    f.Close();
    g_Players.UpdatePlayerFilter();
}
void AddSimpleTooltip(const string&in msg) {
    if (!UI::IsItemHovered()) return;
    UI::SetNextWindowSize(400, 0, UI::Cond::Appearing);
    UI::BeginTooltip();
    UI::TextWrapped(msg);
    UI::EndTooltip();
}
vec2 AdvanceClipPlayersByDelta(NGameGhostClips_SMgr@ mgr, float playbackSpeed = 1.0) {
    auto mainClip = GetMainClipPlayer(mgr);
    auto player = mainClip !is null ? mainClip : GetPBClipPlayer(mgr);
    if (player is null) return vec2();
    auto d = Dev::GetOffsetFloat(player, O_GHOSTCLIPPLAYER_FRAME_DELTA) * playbackSpeed;
    auto t = Dev::GetOffsetFloat(player, O_GHOSTCLIPPLAYER_CURR_TIME) + d;
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_CURR_TIME, t);
    return vec2(t, d);
}
void AfterWindowEnd() {
    UI::PopStyleColor(5);
    UI::PopFont();
}
bool Apply() {
    if (EngineSounds_applied) return true;
    if (setVolumePtr == 0) setVolumePtr = Dev::FindPattern("F3 0F 11 3F F3 0F 11 83 ?? 00 00 00 F3 0F 11 73 ?? E9 ?? ?? ?? ?? 48 8B 03 48 8D 7B ?? BA 00 30 01 10");
    if (setVolumePtr == 0) return false;
    setVolumeOrigBytes = Dev::Patch(setVolumePtr, "90 90 90 90");
    EngineSounds_applied = true;
    return EngineSounds_applied;
}
void AssertGoodPath(string&in path) {
    if (path.Length <= 0 || !path.StartsWith("/")) throw("API Paths should start with '/'!");
}
void BeforeRender() {
    UI::PushFont(S_FontSize == Font::Bold ? g_fontBold : S_FontSize == Font::Large ? g_fontLarge : S_FontSize == Font::Larger ? g_fontLarger : S_FontSize == Font::Mono ? g_fontMono : g_fontStd);
    screen = vec2(Display::GetWidth(), Display::GetHeight());
    screenScaled = screen / UI::GetScale();
    spacing = UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing);
    fp = UI::GetStyleVarVec2(UI::StyleVar::FramePadding);
    ySize = (UI::GetFrameHeightWithSpacing() + spacing.y + fp.y) / UI::GetScale();
    pos = (screenScaled - vec2(S_XWidth * screenScaled.x, ySize)) * vec2(S_ScrubberCenterX ? 0.5 : S_XPosRel, S_YPosRel);
    size = screenScaled * vec2(S_XWidth, 0);
    size.y = ySize;
}
void Cache_LoadGhost(const string&in key) {
    if (Ghosts.Exists(key)) {
        auto j = GhostsArr[int(Ghosts[key])];
        Update_ML_SetGhostLoading(j['wsid']);
        LoadGhostFromUrl(j['fileName'], GetGhostLocalURL(key));
        Update_ML_SetGhostLoaded(j['wsid']);
        NotifySuccess("Loaded ghost.");
    } else NotifyWarning("Ghost not in cache.");
}
string CalcRecId(const string&in wsid, const string&in uid, uint time, uint stamp) {
    return Crypto::MD5(Crypto::MD5(wsid) + Crypto::MD5(uid + tostring(time) + tostring(stamp)));
}
void Call_Ghosts_SetStartTime(CSmArenaRulesMode@ ps, int startTime) {
    g_BlockAllGhostsSetTimeNow = false;
    if (ps is null) return;
    ps.Ghosts_SetStartTime(startTime);
    g_BlockAllGhostsSetTimeNow = true;
}
bool CanFindGPSInClip(CGameCtnMediaClip@ clip, bool checkGhostAndCam = false) {
    if (clip is null) return false;
    bool hasGhost = false;
    bool hasCam = false;
    for (uint i = 0; i < clip.Tracks.Length; i++) {
        if (clip.Tracks[i] is null) continue;
        for (uint j = 0; j < clip.Tracks[i].Blocks.Length; j++) {
            if (clip.Tracks[i].Blocks[j] is null) continue;
            if (cast<CGameCtnMediaBlockEntity>(clip.Tracks[i].Blocks[j]) !is null) hasGhost = true;
            break;
        }
        for (uint j = 0; j < clip.Tracks[i].Blocks.Length; j++) {
            if (clip.Tracks[i].Blocks[j] is null) continue;
            if (cast<CGameCtnMediaBlockCamera>(clip.Tracks[i].Blocks[j]) !is null) hasCam = true;
            break;
        }
    }
    if (checkGhostAndCam && !(hasGhost && hasCam)) return false;
    if (string(clip.Name).ToLower().Contains("gps")) return true;
    for (uint i = 0; i < clip.Tracks.Length; i++) if (clip.Tracks[i] !is null && string(clip.Tracks[i].Name).ToLower().Contains("gps") || CanFindGPSInTrack(clip.Tracks[i])) return true;
    return false;
}
bool CanFindGPSInTextBlock(CGameCtnMediaBlockText@ block) {
    return block !is null && string(block.Text).ToLower().Contains("gps");
}
bool CanFindGPSInTrack(CGameCtnMediaTrack@ track) {
    if (track !is null) for (uint i = 0; i < track.Blocks.Length; i++) if (track.Blocks[i] !is null && (CanFindGPSInTextBlock(cast<CGameCtnMediaBlockText>(track.Blocks[i])) || CanFindGPSInEntityBlock(cast<CGameCtnMediaBlockEntity>(track.Blocks[i])))) return true;
    return false;
}
bool CanFindGPSInEntityBlock(CGameCtnMediaBlockEntity@ block) {
    if (block is null) return false;
    auto nickName = Dev::GetOffsetString(block, 0x68);
    if (nickName.ToLower().Contains("gps")) return true;
    float nnAsFloat;
    if (Text::TryParseFloat(nickName, nnAsFloat) && uint(nnAsFloat) <= _lastMapAuthorTime + 5000) return true;
    return Dev::GetOffsetUint32(block, 0x7C) <= _lastMapAuthorTime + 5000;
}
bool CanFindInGameMTForGPS(CGameCtnMediaClipGroup@ clipGroup) {
    if (clipGroup !is null) for (uint i = 0; i < clipGroup.Clips.Length; i++) if (clipGroup.Clips[i] !is null && CanFindGPSInClip(clipGroup.Clips[i])) return true;
    return false;
}
void ClearTaskCoro() {
    while (true) {
        yield();
        if (tasksToClear.Length == 0) continue;
        for (uint i = 0; i < tasksToClear.Length; i++) tasksToClear[i].Release();
        tasksToClear = {};
    }
}
float Clip_GetDuration(CGameCtnMediaClip@ clip) {
    if (clip is null) return 0;
    float maxEnd = 0;
    for (uint i = 0; i < _activeClip.Tracks.Length; i++) if (_activeClip.Tracks[i] !is null && _activeClip.Tracks[i].Blocks.Length > 0) maxEnd = Math::Max(_activeClip.Tracks[i].Blocks[_activeClip.Tracks[i].Blocks.Length - 1].End, maxEnd);
    return maxEnd;
}
void CopiableLabel(const string&in label, const string&in copy, bool useCols = false) {
    bool clicked;
    if (useCols) {
        UI::Text(label);
        UI::NextColumn();
        UI::Text(copy);
        clicked = UI::IsItemClicked();
        UI::NextColumn();
    } else {
        UI::Text(label + ": " + copy);
        clicked = UI::IsItemClicked();
    }
    if (clicked) {
        IO::SetClipboard(copy);
        Notify("Copied: " + copy);
    }
}
float CSmArenaRules_GetGhostAlpha(CSmArenaRules@ arenaRules) {
    return Dev::GetOffsetFloat(arenaRules, O_CSMARENARULES_MAXGHOSTALPHA);
}
void CSmArenaRules_SetGhostAlpha(CSmArenaRules@ arenaRules, float maxGhostAlpha) {
    Dev::SetOffset(arenaRules, O_CSMARENARULES_MAXGHOSTALPHA, maxGhostAlpha);
}
float DrawAdvancedScrubberExtras(CSmArenaRulesMode@ ps, float btnWidth, bool isSpectating, float setProg) {
    auto forcedCamType = ps.UIManager.UIAll.SpectatorForceCameraType;
    UI::BeginDisabled(!isSpectating);
    bool exit = UI::Button(Icons::Reply + "##scrubber-back", vec2(btnWidth, 0));
    UI::EndDisabled();
    UI::SameLine();
    bool reset = UI::Button(Icons::Refresh + "##scrubber-toggle", vec2(btnWidth, 0));
    UI::SameLine();
    bool stepBack = UI::Button(scrubberMgr.IsPaused ? Icons::StepBackward : Icons::Backward + "##scrubber-step-back", vec2(btnWidth, 0));
    UI::SameLine();
    bool stepFwd = UI::Button((scrubberMgr.IsPaused ? Icons::StepForward : Icons::Forward) + "##scrubber-step-fwd", vec2(btnWidth, 0));
    UI::SameLine();
    bool clickCamera = UI::Button((forcedCamType == 0 ? Icons::VideoCamera : forcedCamType == 2 ? Icons::Arrows : Icons::Camera) + "##scrubber-toggle-cam", vec2(btnWidth, 0));
    bool rmbCamera = UI::IsItemHovered() && UI::IsMouseClicked(UI::MouseButton::Right);
    AddSimpleTooltip("While spectating, cycle between cinematic cam, free cam, and the player camera.");
    UI::SameLine();
    bool clickCycleCams = UI::Button(tostring(S_SpecCamera) + "##scrubber-spec-cam", vec2(btnWidth, 0));
    AddSimpleTooltip("Force the camera you spectate ghosts with (1, 2, 3) -- does not override mediatracker.");
    if (UI::BeginPopupContextItem("ctx-ghost-cams")) {
        if (UI::MenuItem("None", "", S_SpecCamera == ScrubberSpecCamera::None)) S_SpecCamera = ScrubberSpecCamera::None;
        if (UI::MenuItem("Cam1", "", S_SpecCamera == ScrubberSpecCamera::Cam1)) S_SpecCamera = ScrubberSpecCamera::Cam1;
        if (UI::MenuItem("Cam2", "", S_SpecCamera == ScrubberSpecCamera::Cam2)) S_SpecCamera = ScrubberSpecCamera::Cam2;
        if (UI::MenuItem("Cam3", "", S_SpecCamera == ScrubberSpecCamera::Cam3)) S_SpecCamera = ScrubberSpecCamera::Cam3;
        if (UI::MenuItem("BW", "", S_SpecCamera == ScrubberSpecCamera::BW)) S_SpecCamera = ScrubberSpecCamera::BW;
        UI::EndPopup();
    }
    UI::BeginDisabled(S_SpecCamera == ScrubberSpecCamera::None);
    UI::EndDisabled();
    UI::SameLine();
    DrawUnlockTimelineButton(ps);
    UI::SameLine();
    S_GhostOpacityOverrideOnline = UI::Checkbox("Set Ghost Opacity", S_GhostOpacityOverrideOnline);
    UI::SameLine();
    UI::PushItemWidth(75);
    UI::BeginDisabled(!S_GhostOpacityOverrideOnline);
    S_GhostOpacitySolo = UI::SliderFloat("##ghostopac", S_GhostOpacitySolo, 0, 1);
    UI::EndDisabled();
    UI::PopItemWidth();
    bool clickSetOffset = false;
    if (exit) {
        scrubberMgr.SetPlayback();
        auto cp = GetApp().CurrentPlayground;
        if (ps !is null && ps.UIManager !is null && cp !is null) {
            MLHook::Queue_PG_SendCustomEvent("TMGame_Record_Spectate", { "" });
            Call_Ghosts_SetStartTime(ps, -1);
            ps.UIManager.UIAll.UISequence = CGamePlaygroundUIConfig::EUISequence::Playing;
            ps.UIManager.UIAll.ForceSpectator = false;
            ps.UIManager.UIAll.SpectatorForceCameraType = 15;
            ps.UIManager.UIAll.Spectator_SetForcedTarget_Clear();
            bool spawnIsMultilap = false;
            CGameScriptMapSpawn@ spawn;
            for (uint i = 0; i < ps.MapLandmarks.Length; i++) {
                bool isMultilap = ps.MapLandmarks[i].Tag == "StartFinish";
                if (ps.MapLandmarks[i].Tag != "Spawn" && !isMultilap) continue;
                if (isMultilap) {
                    if (ps.MapLandmarks[i].PlayerSpawn !is null && ps.MapLandmarks[i].Waypoint !is null && ps.MapLandmarks[i].Waypoint.IsMultiLap) {
                        spawnIsMultilap = true;
                        @spawn = ps.MapLandmarks[i].PlayerSpawn;
                    }
                } else if (spawn is null || spawnIsMultilap) {
                    spawnIsMultilap = false;
                    @spawn = ps.MapLandmarks[i].PlayerSpawn;
                }
            }
            ps.SpawnPlayer(cast<CSmScriptPlayer>(cast<CSmPlayer>(cp.Players[0]).ScriptAPI), 0, 0, spawn, ps.Now);
        }
    }
    if (reset) setProg = 0.0001;
    if (stepBack || stepFwd) {
        if (scrubberMgr.IsPaused) {
            float progDelta = 10.0 * Math::Abs(scrubberMgr.playbackSpeed);
            scrubberMgr.SetPaused(scrubberMgr.pauseAt + progDelta * (stepBack ? -1. : 1.), true);
        } else scrubberMgr.SetProgress(scrubberMgr.pauseAt + 5000.0 * Math::Abs(scrubberMgr.playbackSpeed) * (stepBack ? -1. : 1.));
    }
    if (clickCycleCams) S_SpecCamera = S_SpecCamera == ScrubberSpecCamera::None ? ScrubberSpecCamera::Cam1 : S_SpecCamera == ScrubberSpecCamera::Cam1 ? ScrubberSpecCamera::Cam2 : S_SpecCamera == ScrubberSpecCamera::Cam2 ? ScrubberSpecCamera::Cam3 : S_SpecCamera == ScrubberSpecCamera::Cam3 ? ScrubberSpecCamera::BW : ScrubberSpecCamera::None;
    else if (clickCamera || rmbCamera) {
        bool fwd = !rmbCamera;
        auto newCam = forcedCamType;
        if (forcedCamType == 0) newCam = fwd ? 2 : 3;
        if (forcedCamType == 1) newCam = fwd ? 0 : 2;
        if (forcedCamType == 2) newCam = fwd ? 3 : 0;
        if (forcedCamType >= 3) newCam = fwd ? 0 : 2;
        ps.UIManager.UIAll.SpectatorForceCameraType = lastSetForcedCamera = newCam;
        if (newCam == 2 && GetApp().CurrentPlayground.GameTerminals[0] !is null) Dev::SetOffset(GetApp().CurrentPlayground.GameTerminals[0], GetOffset("CGameTerminal", "GUIPlayer") + 0x40, 0x0);
    } else if (clickSetOffset) {
        warn("DEPRECATED FUNCTION CALLED: UpdateGhostsSetOffsets");
        warn("Disabled to prevent cheating with ghost offsets");
    }
    return setProg;
}
void DrawInputFlag(bool on, const string&in mark) {
    UI::AlignTextToFramePadding();
    if (on) UI::Text(mark);
    else UI::TextDisabled("·");
}
void DrawInputsForVisId(uint targetVisId) {
    CSceneVehicleVis@[] viss = VehicleState::GetAllVis(GetApp().GameScene);
    CSceneVehicleVis@ found;
    for (uint i = 0; i < viss.Length; i++)
        if (Dev::GetOffsetUint32(viss[i], 0) == targetVisId) {
            @found = viss[i];
            break;
        }
    if (found !is null) {
        auto inputsSize = vec2(S_InputsHeight * 2, S_InputsHeight) * screen.y;
        nvg::Translate((screen - inputsSize) * vec2(S_InputsPosX, S_InputsPosY) + inputsSize);
        if (inputs_padding < 0) inputs_padding = float(Display::GetHeight()) * 0.004;
        vec2 keySize = vec2((inputsSize.x - inputs_padding * 2) / 3, (inputsSize.y - inputs_padding) / 2);
        nvg::Translate(inputsSize * -1);
        RenderKey(vec2(keySize.x + inputs_padding, 0), keySize, Icons::AngleUp, found.AsyncState.InputGasPedal);
        RenderKey(vec2(keySize.x + inputs_padding, keySize.y + inputs_padding), keySize, Icons::AngleDown, found.AsyncState.InputIsBraking ? 1.0f : found.AsyncState.InputBrakePedal);
        RenderKey(vec2(0, keySize.y + inputs_padding), keySize, Icons::AngleLeft, found.AsyncState.InputSteer < 0 ? Math::Abs(found.AsyncState.InputSteer) : 0.0f, -1, S_ShowSteeringPct);
        RenderKey(vec2(keySize.x * 2 + inputs_padding * 2, keySize.y + inputs_padding), keySize, Icons::AngleRight, found.AsyncState.InputSteer > 0 ? found.AsyncState.InputSteer : 0.0f, 1, S_ShowSteeringPct);
        nvg::ResetTransform();
    }
}
void DrawInputsRow(GhostInputRow@ row) {
    UI::TableNextRow();
    if (row !is null && row.IsCheckpoint) UI::TableSetBgColor(UI::TableBgTarget::RowBg0, row.isFinish ? vec4(0.75f, 0.28f, 0.28f, 0.45f) : vec4(0.25f, 0.48f, 0.85f, 0.40f));
    UI::TableNextColumn();
    if (row is null) {
        TextATFP("--");
        return;
    }
    if (row.IsCheckpoint) {
        TextATFP(Time::Format(row.time));
        UI::TableNextColumn();
        UI::Text(row.isFinish ? "Finish" : "CP " + row.cpNumber);
        return;
    }
    TmInputChange@ c = row.input;
    if (c is null) {
        TextATFP("--");
        return;
    }
    TextATFP(Time::Format(c.Time));
    UI::TableNextColumn();
    TextATFP((c.SteerF < 0.0f ? "L" : c.SteerF > 0.0f ? "R" : "") + Text::Format("%+.2f", c.SteerF));
    UI::TableNextColumn();
    DrawInputFlag(c.Gas, "A");
    UI::TableNextColumn();
    DrawInputFlag(c.Brake, "B");
    UI::TableNextColumn();
    DrawInputFlag(c.Horn, "H");
    UI::TableNextColumn();
    TextATFP(c is null ? "" : (c.Respawn ? "R" : "") + (c.SecondaryRespawn ? (c.Respawn ? "+S" : "S") : ""));
    UI::TableNextColumn();
    TextATFP((c is null || c.MouseX == 0 && c.MouseY == 0) ? "" : tostring(c.MouseX) + ", " + c.MouseY);
    UI::TableNextColumn();
    TextATFP(tostring(c.Tick));
    UI::TableNextColumn();
    string s;
    if (c !is null) {
        if (c.ActionSlot1) s += "s1";
        if (c.ActionSlot2) s += "s2";
        if (c.ActionSlot3) s += "s3";
        if (c.ActionSlot4) s += "s4";
        if (c.ActionSlot5) s += "ak1";
        if (c.ActionSlot6) s += "ak2";
        if (c.ActionSlot7) s += "ak3";
        if (c.ActionSlot8) s += "ak4";
        if (c.ActionSlot9) s += "ak5";
        if (c.ActionSlot0) s += "s0";
    }
    TextATFP(s);
}
void DrawPlayerFavButton(const string&in login) {
    if (Favorites.Exists(login) && bool(FavoritesArr[int(Favorites[login])]['f'])) {
        if (UI::ButtonColored(Icons::Star + "##" + login, .3) && Favorites.Exists(login)) {
            auto j = FavoritesArr[int(Favorites[login])];
            Favorites.Delete(login);
            j['f'] = false;
            SaveFavoriteToCache(j);
            g_Favorites.UpdatePlayerFilter();
        }
    } else if (UI::Button(Icons::StarO + "##" + login)) {
        auto j = Json::Object();
        j['key'] = login;
        j['f'] = true;
        if (Favorites.Exists(login)) {
            @j = FavoritesArr[int(Favorites[login])];
            j['f'] = true;
        } else {
            Favorites[login] = FavoritesArr.Length;
            FavoritesArr.InsertLast(j);
        }
        SaveFavoriteToCache(j);
        g_Favorites.UpdatePlayerFilter();
    }
}
void DrawScrubber() {
    if (!S_ScrubberWhenOverlayOff && !UI::IsOverlayShown() || !S_ScrubberWhenUIOff && !UI::IsGameUIVisible()) return;
    auto cp = cast<CSmArenaClient>(GetApp().CurrentPlayground);
    if (cp is null || (GetApp().Network.PlaygroundClientScriptAPI !is null && GetApp().Network.PlaygroundClientScriptAPI.IsInGameMenuDisplayed)) return;
    if (GPSScrubbing_Active()) {
        BeforeRender();
        SetUpWindow();
        if (UI::Begin("gpsscrub", UI::WindowFlags::NoTitleBar | UI::WindowFlags::NoResize)) {
            auto clipPlayer = GetCurrPgMediaClipPlayer(GetApp());
            auto pcsapi = GetApp().Network.PlaygroundClientScriptAPI;
            uint pgNow = pcsapi is null ? 0 : pcsapi.GameTime;
            double t = pgNow - Dev::GetOffsetUint32(clipPlayer, O_GHOSTCLIPPLAYER_START_TIME);
            float scrubberWidth = UI::GetContentRegionAvail().x;
            float setWidth = scrubberWidth / UI::GetScale();
            UI::SetNextItemWidth(setWidth);
            int64 maxTime = int64(_activeClipDuration * 1000.0);
            string labelTime = Time::Format(int64(Math::Abs(t)));
            if (t < 0) labelTime = "-" + labelTime;
            auto fmtString = labelTime + " / " + Time::Format(maxTime);
            _lastScrub_t = t;
            _lastScrub_max = maxTime;
            auto setProg = UI::SliderFloat("##scrb-gps", t, 0.0, float(maxTime), fmtString, UI::SliderFlags::NoInput);
            if (UI::IsItemClicked() || setProg != t) {
                Dev::SetOffset(clipPlayer, O_GHOSTCLIPPLAYER_START_TIME, pgNow - ((uint(setProg) > pgNow) ? pgNow : uint(setProg)));
                _hasClipTimeToSet = true;
                _clipTimeToSet = setProg / 1000.0;
            }
        }
        UI::End();
        AfterWindowEnd();
        if (S_ShowInputsWhileSpectatingGhosts && (UI::IsGameUIVisible() || S_ShowInputsWhenUIHidden)) {
            auto gc = Dev::GetOffsetNod(GetApp(), O_APP_GAMECAM);
            uint visId = gc is null ? 0x0FF00000 : Dev::GetOffsetUint32(gc, 0x2c8);
            if (visId < 0x0F000000 && visId & 0x04000000 != 0) DrawInputsForVisId(visId);
        }
        return;
    }
    auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
    if (ps is null) return;
    if (S_AutoUnlockTimelineSolo) {
        if (!S_AutoUnlockTimelineSolo || ps is null || GetApp().Editor !is null || IsTimerUnlocked(ps) || ps.UIManager.UIAll.UISequence == 0 || ps.UIManager.UIAll.UISequence == CGamePlaygroundUIConfig::EUISequence::Finish || ps.UIManager.UIAll.UISequence == CGamePlaygroundUIConfig::EUISequence::UIInteraction || ps.UIManager.UIAll.UISequence == CGamePlaygroundUIConfig::EUISequence::EndRound || IsPlayerDriving() || !IsSpectatingGhost(ps) || int(ps.Now) < 0 || ps.Now < 3500) return;
        log_info("Auto-unlocking timeline; ps.Now: " + ps.Now + "; ps.StartTime: " + ps.StartTime + "; ps.UIManager.UIAll.UISequence: " + ps.UIManager.UIAll.UISequence);
        UnlockPlaygroundTimer(ps);
        startnew(ManuallyAdvanceScrubberAfterAutoUnlock);
    }
    if (ps.UIManager.UIAll.UISequence == CGamePlaygroundUIConfig::EUISequence::Finish || UI::CurrentActionMap() == "MenuInputsMap") return;
    bool isSpectating = IsSpectatingGhost();
    auto player = cp.Players.Length > 0 ? cast<CSmPlayer>(cp.Players[0]) : null;
    int playerStartTime = player !is null ? player.StartTime : 0;
    BeforeRender();
    if (S_NeverHideScrubber || scrubberMgr.isScrubbing || (int(GetApp().InputPort.MouseVisibility) == 0 && Within(UI::GetMousePos() / UI::GetScale(), vec4(pos, size)))) lastHover = Time::Now;
    auto @mgr = Get(GetApp());
    if (!((isSpectating || S_ShowScrubberBeforeStart && (int(ps.StartTime) - ps.Now > 0 || uint(playerStartTime) > ps.Now) || Time::Now - lastHover < S_HoverHideDelay) && scrubberMgr !is null && mgr !is null)) {
        UI::PopFont();
        return;
    }
    if (isSpectating && S_ShowInputsWhileSpectatingGhosts && (UI::IsGameUIVisible() || S_ShowInputsWhenUIHidden) && (!S_HideInputsIfOnlyGhost || mgr.Ghosts.Length > 1) && mgr.Ghosts.Length > 0 && ps !is null) {
        auto g = GetGhostFromInstanceId(mgr, GetCurrentlySpecdGhostInstanceId(ps));
        if (g !is null) {
            auto ghostVisId = Dev::GetOffsetUint32(g, 0x0);
            if (ghostVisId < 0x0F000000 && ghostVisId & 0x04000000 != 0) DrawInputsForVisId(ghostVisId);
        }
    }
    bool drawAdvOnTop = S_ForceShowAdvOnTop || (pos.y + (ySize * 2.) / UI::GetScale() > screen.y);
    if (drawAdvOnTop && (showAdvanced || S_AlwaysShowAdv)) pos.y -= (ySize - (spacing.y + fp.y) / UI::GetScale());
    SetUpWindow();
    if (UI::Begin("scrubber", UI::WindowFlags::NoTitleBar | UI::WindowFlags::NoResize)) {
        if (!GameVersionSafe) throw("Call to unsafe dev method");
        bool ghostsNotVisible = Dev::GetOffsetUint32(GetApp().CurrentProfile, 0xa8) != 1;
        double startTime = Math::Max(playerStartTime, lastGhostsStartOrSpawnTime);
        lastDraw_StartTime = uint(startTime);
        double t = (double(ps.Now) - startTime) + double(scrubberMgr.subSecondOffset);
        auto btnWidth = Math::Lerp(40., 50., Math::Clamp(Math::InvLerp(1920., 3440., screen.x), 0., 1.)) * ((S_FontSize == Font::Large ? 20. : S_FontSize == Font::Larger ? 26. : 16.) / 16.) * UI::GetScale();
        auto btnWidthFull = btnWidth + spacing.x;
        float setProg = scrubberMgr.pauseAt;
        if (scrubberMgr.pauseAt == 0.0) setProg = t > -2000.0 ? t : -2000.0;
        if (Math::Abs(t - setProg) > 2.0) log_debug('t and setprog differet at init: ' + vec2(t, setProg).ToString() + "; " + ps.Now + ", " + playerStartTime + ", " + lastGhostsStartOrSpawnTime);
        if ((showAdvanced || S_AlwaysShowAdv) && drawAdvOnTop) setProg = DrawAdvancedScrubberExtras(ps, btnWidth, isSpectating, setProg);
        bool clickTogglePause = false;
        bool expand = UI::Button(Icons::Expand + "##scrubber-expand", vec2(btnWidth, 0));
        UI::SameLine();
        clickTogglePause = UI::Button((scrubberMgr.IsPaused ? Icons::Play : Icons::Pause) + "##scrubber-toggle", vec2(btnWidth, 0)) || clickTogglePause;
        UI::SameLine();
        auto nbBtns = 4;
        if (lastLoadedGhostRaceTime == 0 && mgr.Ghosts.Length > 0) lastLoadedGhostRaceTime = mgr.Ghosts[0].GhostModel.RaceTime;
        float scrubberWidth = (UI::GetCursorPos().x + UI::GetContentRegionAvail().x - btnWidthFull * nbBtns - spacing.x);
        UI::SetNextItemWidth(scrubberWidth / UI::GetScale());
        UpdateMaxScrubberTime(ps);
        string labelTime = Time::Format(int64(Math::Max(t, setProg)) + int64(lastSetGhostOffset));
        auto fmtString = labelTime + " / " + Time::Format(int64(maxTime + lastSetGhostOffset)) + (ghostsNotVisible ? " (Ghosts Off)" : "");
        float minTime = Math::Min(0.0, float(int(ps.Now)) - float(playerStartTime) - 10.0);
        minTime = Math::Max(minTime, -1600.0);
        auto progBefore = setProg;
        setProg = UI::SliderFloat("##ghost-scrub", setProg, minTime, Math::Max(maxTime, t), fmtString, UI::SliderFlags::NoInput);
        bool startedScrub = UI::IsItemClicked();
        clickTogglePause = (UI::IsItemHovered() && !scrubberMgr.isScrubbing && UI::IsMouseClicked(UI::MouseButton::Right)) || clickTogglePause;
        if (progBefore != setProg && scrubberMgr.isScrubbing && UI::IsKeyDown(UI::Key::LeftShift)) setProg = (setProg - progBefore) * 0.1 + progBefore;
        UI::SameLine();
        bool changeCurrSpeed = UI::Button(Text::Format("%." + (Math::Abs(scrubberMgr.playbackSpeed) < 0.5 ? 2 : 1) + "fx", scrubberMgr.playbackSpeed) + "##scrubber-next-speed", vec2(btnWidth, 0));
        bool currSpeedBw = UI::IsItemHovered() && UI::IsMouseClicked(UI::MouseButton::Right);
        UI::SameLine();
        UI::BeginDisabled(S_AlwaysShowAdv);
        bool toggleAdv = UI::Button(Icons::Cogs + "##scrubber-toggle-adv", vec2(btnWidth, 0));
        UI::EndDisabled();
        bool shouldSoftenEngineSounds = scrubberMgr.IsPaused || scrubberMgr.playbackSpeed <= 0.5 || scrubberMgr.isScrubbing;
        if (shouldSoftenEngineSounds && S_SoftenEngineSounds) {
            if (Apply() && lastSetEngineSounds + 100 < Time::Now) {
                lastSetEngineSounds = Time::Now;
                auto lerp_t = Math::Clamp(scrubberMgr.playbackSpeed, 0.1, 0.8) - 0.1;
                startnew(SetEngineSoundVolumeDB, Math::Lerp(S_EngineSoundsDB, 0.0, Math::Clamp(lerp_t * lerp_t, 0.0, 1.0)));
            }
        } else Unapply();
        if (toggleAdv) showAdvanced = !showAdvanced;
        if (showAdvanced || S_AlwaysShowAdv) {
            if (!drawAdvOnTop) setProg = DrawAdvancedScrubberExtras(ps, btnWidth, isSpectating, setProg);
            else if (toggleAdv) {
                UI::AlignTextToFramePadding();
                UI::Text("");
            }
        }
        if (startedScrub) scrubberMgr.StartScrubWatcher();
        if (expand) {
            if (S_ShowWindow && !UI::IsOverlayShown()) UI::ShowOverlay();
            else {
                S_ShowWindow = !S_ShowWindow;
                if (S_ShowWindow && !UI::IsOverlayShown()) UI::ShowOverlay();
            }
        }
        if (clickTogglePause && !scrubberMgr.isScrubbing) scrubberMgr.TogglePause(scrubberMgr.pauseAt + 5.0 * scrubberMgr.playbackSpeed);
        else if (lastSetStartTime < 0 && !scrubberMgr.isScrubbing) scrubberMgr.pauseAt = t;
        else if (((t * setProg == 0. && t != setProg) || (t > 0.)) && Math::Abs(t - setProg) > 0.01f) {
            log_debug('t and setProg different: ' + vec2(t, setProg).ToString() + "; " + ps.Now + ", " + playerStartTime + ", " + lastGhostsStartOrSpawnTime);
            scrubberMgr.SetProgress(setProg, scrubberMgr.isScrubbing);
            t = setProg;
        }
        if (changeCurrSpeed || currSpeedBw) scrubberMgr.CyclePlaybackSpeed(currSpeedBw);
        if (Within(UI::GetMousePos(), vec4(UI::GetWindowPos(), UI::GetWindowSize()))) lastHover = Time::Now;
    }
    UI::End();
    AfterWindowEnd();
}
bool DrawUnlockTimelineButton(CSmArenaRulesMode@ ps) {
    UI::BeginDisabled(IsTimerUnlocked(ps) || IsPlayerDriving());
    auto ret = UI::Button("Unlock Timeline");
    if (ret) UnlockPlaygroundTimer(ps);
    UI::EndDisabled();
    return ret;
}
void DrawValLabel(const string&in v, const string&in l) {
    UI::Text(l + ": ");
    UI::NextColumn();
    UI::Text(v);
    UI::NextColumn();
}
void DrawValLabel(uint v, const string&in l) {
    DrawValLabel(tostring(v), l);
}
void DrawValLabel(float v, const string&in l) {
    DrawValLabel(tostring(v), l);
}
void DrawValLabel(bool v, const string&in l) {
    DrawValLabel(tostring(v), l);
}
void ForceGhostAlphaLoop() {
    auto app = GetApp();
    while (true) {
        yield();
        if (!S_GhostOpacityOverrideOnline && !S_SetGhostAlphaTo1) {
            sleep(91);
            continue;
        }
        if (app.PlaygroundScript !is null) {
            if (S_SetGhostAlphaTo1) cast<CSmArenaRulesMode>(app.PlaygroundScript).Ghosts_SetMaxAlpha(S_GhostOpacitySolo);
            sleep(131);
            continue;
        } else if (S_GhostOpacityOverrideOnline && app.CurrentPlayground !is null) {
            if (lastTaCheck + 1000 <= Time::Now) {
                lastTaCheck = Time::Now;
                auto si = cast<CTrackManiaNetworkServerInfo>(app.Network.ServerInfo);
                lastTaCheckResult = si.CurGameModeStr == "TM_TimeAttack_Online" || si.CurGameModeStr == "TM_COTDQualifications_Online";
            }
            if (!lastTaCheckResult) {
                sleep(91);
                continue;
            }
            auto cp = cast<CSmArenaClient>(app.CurrentPlayground);
            if (cp !is null && cp.Arena !is null && cp.Arena.Rules !is null) CSmArenaRules_SetGhostAlpha(cp.Arena.Rules, S_GhostOpacityTimeAttack);
        }
    }
}
NGameGhostClips_SMgr@ Get(CGameCtnApp@ app) {
    if (app.GameScene is null) return null;
    if (GhostClipsMgrOffset == 0) {
        auto wantedTypeId = Reflection::GetType("NGameGhostClips_SMgr").ID;
        if (GetApp().GameScene is null) return null;
        auto mgrsListOff = GetOffset("ISceneVis", "HackScene") - 0x18;
        auto mgrs = Dev::GetOffsetNod(GetApp().GameScene, mgrsListOff);
        if (mgrs is null) return null;
        auto mgrCount = Dev::GetOffsetUint32(GetApp().GameScene, mgrsListOff + 0x8);
        for (uint i = 0; i < mgrCount; i++)
            if (Dev::GetOffsetUint32(mgrs, i * 0x18) == wantedTypeId) {
                GhostClipsMgrOffset = Dev::GetOffsetUint32(mgrs, i * 0x18 + 0x10) * 0x8 + 0x10;
                break;
            }
        if (GhostClipsMgrOffset == 0) return null;
    }
    return Dev::ForceCast<NGameGhostClips_SMgr@>(Dev::GetOffsetNod(app.GameScene, GhostClipsMgrOffset)).Get();
}
uint GetCurrentGhostTime(NGameGhostClips_SMgr@ mgr) {
    if (mgr.Ghosts.Length == 0) return uint(-1);
    auto clipPlayer = GetMainClipPlayer(mgr);
    if (clipPlayer is null) @clipPlayer = GetPBClipPlayer(mgr);
    if (clipPlayer is null) {
        warn("no loaded ghosts");
        return uint(-1);
    }
    return Dev::GetOffsetUint32(clipPlayer, O_GHOSTCLIPPLAYER_START_TIME);
}
uint GetCurrentlySpecdGhostInstanceId(CSmArenaRulesMode@ ps) {
    if (ps is null) return 0x0FF00000;
    auto currInstIdOffset = GetOffset("CGamePlaygroundUIConfig", "SpectatorCamAutoLatitude") - 0x14;
    uint instId = Dev::GetOffsetUint32(ps.UIManager.UIAll, currInstIdOffset);
    uint specFlag = Dev::GetOffsetUint32(ps.UIManager.UIAll, currInstIdOffset - 0x4);
    if (specFlag != 6) {
        log_trace('spec target type == ' + specFlag + ' (not ghost); ghost inst id is: ' + Text::Format("#%08x", instId));
        return 0x0FF00000;
    }
    return instId;
}
CGameCtnMediaClipPlayer@ GetCurrPgMediaClipPlayer(CGameCtnApp@ app) {
    return (app.CurrentPlayground !is null && app.CurrentPlayground.GameTerminals.Length > 0) ? app.CurrentPlayground.GameTerminals[0].MediaClipPlayer : null;
}
void GetFavoritesFromNameFilter(const string&in filter, Json::Value@[]@ arr) {
    string fLower = filter.ToLower();
    for (uint i = 0; i < FavoritesArr.Length; i++) {
        auto j = FavoritesArr[i];
        if (!bool(j['f'])) continue;
        string key = j['key'];
        if (!Logins.Exists(key)) {
            warn("Missing login finding favs: " + key);
            continue;
        }
        auto login = GetLogin(key);
        auto names = login['names'].GetKeys();
        for (uint n = 0; n < names.Length; n++)
            if (MatchFilter(fLower, string(names[n]))) {
                arr.InsertLast(login);
                break;
            }
    }
}
string[] GetGhostClipPlayerDebugValues(CGameCtnMediaClipPlayer@ player) {
    if (player is null) return { "not found" };
    return { "totalTime:", tostring(Dev::GetOffsetFloat(player, O_GHOSTCLIPPLAYER_TOTAL_TIME)), "curTime:", tostring(Dev::GetOffsetFloat(player, O_GHOSTCLIPPLAYER_CURR_TIME)), "doMotionInterp:", tostring(Dev::GetOffsetUint32(player, O_GHOSTCLIPPLAYER_DO_MOTION_INTERP)), "doDeltaAdvance:", tostring(Dev::GetOffsetUint32(player, O_GHOSTCLIPPLAYER_DO_DELTA_ADVANCE)), "1B0: " + Dev::GetOffsetFloat(player, O_GHOSTCLIPPLAYER_TIME_SPEED_1), "318: " + Dev::GetOffsetFloat(player, O_GHOSTCLIPPLAYER_TIME_SPEED_2), "33C: " + Dev::GetOffsetFloat(player, O_GHOSTCLIPPLAYER_TIME_SPEED_3), "CanPause:", tostring(Dev::GetOffsetUint32(player, O_GHOSTCLIPPLAYER_IS_PLAYING)) };
}
string GetGhostFilename(const string&in key) {
    auto r = GHOSTS_DIR + key;
    if (!key.EndsWith(".ghost.gbx")) r += ".ghost.gbx";
    return r;
}
NGameGhostClips_SClipPlayerGhost@ GetGhostFromInstanceId(NGameGhostClips_SMgr@ mgr, uint instanceId) {
    auto lsb = instanceId & 0x000FFFFF;
    auto bufCapacity = Dev::GetOffsetUint32(mgr, GhostInstIdsOffset + 0x10);
    if (lsb > bufCapacity) {
        warn('unexpectedly high ghost instance ID: ' + Text::Format("0x%08x", lsb));
        return null;
    }
    for (uint i = 0; i < bufCapacity; i++) if (GetInstanceIdAtIx(mgr, i) == instanceId) return mgr.Ghosts[i];
    return null;
}
string GetGhostLocalURL(const string&in key) {
    return HTTP_BASE_URL + "get_ghost/" + key;
}
void GetGhostsForMap(const string&in uid, Json::Value@[]@ arr) {
    if (uid.Length == 0) return;
    for (uint i = 0; i < GhostsArr.Length; i++) {
        auto j = GhostsArr[i];
        if (uid == string(j['uid'])) arr.InsertLast(j);
    }
}
uint GetInstanceIdAtIx(NGameGhostClips_SMgr@ mgr, uint ix) {
    if (mgr is null) return uint(-1);
    auto bufOffset = GhostInstIdsOffset;
    auto bufPtr = Dev::GetOffsetUint64(mgr, bufOffset);
    auto bufLen = Dev::GetOffsetUint32(mgr, bufOffset + 0xC);
    auto bufCapacity = Dev::GetOffsetUint32(mgr, bufOffset + 0x10);
    if (bufLen == 0 || bufCapacity == 0 || bufLen <= ix || bufPtr == 0 || bufPtr % 8 != 0) return uint(-1);
    auto slot = Dev::ReadUInt32(bufPtr + (bufCapacity * 4) + ix * 4);
    return (Dev::ReadUInt32(bufPtr + slot * 4) & 0xFF000000) + slot;
}
Json::Value@ GetLogin(const string&in login) {
    return LoginsArr[int(Logins[login])];
}
CGameCtnMediaClipPlayer@ GetMainClipPlayer(NGameGhostClips_SMgr@ mgr) {
    return cast<CGameCtnMediaClipPlayer>(Dev::GetOffsetNod(mgr, 0x30));
}
CMapRecord@[]@ GetMapPlayerListRecordList(string[]@ wsids, const string&in mapUid) {
    auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
    MwFastBuffer<wstring> wsidsBuf;
    for (uint i = 0; i < wsids.Length; i++) wsidsBuf.Add(wsids[i]);
    auto resp = ps.ScoreMgr.Map_GetPlayerListRecordList(ps.UserMgr.Users[0].Id, wsidsBuf, mapUid, "PersonalBest", "", "TimeAttack", "");
    WaitAndClearTaskLater(resp, ps.ScoreMgr);
    if (resp.HasFailed || !resp.HasSucceeded) {
        log_warn('GetMapPlayerListRecordList failed: ' + resp.ErrorCode + ", " + resp.ErrorType + ", " + resp.ErrorDescription);
        return null;
    }
    CMapRecord@[] ret;
    log_debug('GetMapPlayerListRecordList found ' + resp.MapRecordList.Length + ' records for ' + wsidsBuf.Length + ' players.');
    log_debug('wsids: ' + Text::Join(wsids, ','));
    for (uint i = 0; i < resp.MapRecordList.Length; i++) ret.InsertLast(resp.MapRecordList[i]);
    return ret;
}
uint GetMaxGhostDuration(CGameCtnApp@ app) {
    return GetMaxGhostDuration(Get(app));
}
uint GetMaxGhostDuration(NGameGhostClips_SMgr@ mgr) {
    uint maxTime = 0;
    for (uint i = 0; i < mgr.Ghosts.Length; i++) maxTime = Math::Max(mgr.Ghosts[i].GhostModel.RaceTime, maxTime);
    return maxTime;
}
uint16 GetOffset(const string&in className, const string&in memberName) {
    return Reflection::GetType(className).GetMember(memberName).Offset;
}
CGameCtnMediaClipPlayer@ GetPBClipPlayer(NGameGhostClips_SMgr@ mgr) {
    return cast<CGameCtnMediaClipPlayer>(Dev::GetOffsetNod(mgr, 0x50));
}
void GetPlayersFromNameFilter(const string&in filter, Json::Value@[]@ arr) {
    string fLower = filter.ToLower();
    for (uint i = 0; i < LoginsArr.Length; i++) {
        auto names = LoginsArr[i]['names'].GetKeys();
        for (uint n = 0; n < names.Length; n++)
            if (MatchFilter(fLower, string(names[n]))) {
                arr.InsertLast(LoginsArr[i]);
                break;
            }
    }
}
CPlugSound@ GetSound_SpecialBoostLoop() {
    auto boostSoundFid = Fids::GetGame("GameData/Vehicles/Cars/CommonMedia/Audio/SpecialBoost_Loop.Sound.Gbx");
    if (boostSoundFid is null) throw("GetSound_SpecialBoostLoop: boostSoundFid is null");
    auto boostSound = cast<CPlugSound>(Fids::Preload(boostSoundFid));
    if (boostSound is null) throw("GetSound_SpecialBoostLoop: boostSound is null");
    return boostSound;
}
CPlugSoundSurface@ GetSoundSurf_CommonCarWheels() {
    auto wheelSurfFid = Fids::GetGame("GameData/Vehicles/Cars/CommonMedia/Audio/WheelSurface.SoundSurface.Gbx");
    if (wheelSurfFid is null) throw("GetSoundSurf_CommonCarWheels: wheelSurfFid is null");
    auto wheelSurf = cast<CPlugSoundSurface>(Fids::Preload(wheelSurfFid));
    if (wheelSurf is null) throw("GetSoundSurf_CommonCarWheels: wheelSurf is null");
    return wheelSurf;
}
bool GetStatusFromOpenplanet() {
    trace('Version Compat URL: ' + configUrl);
    auto req = Net::HttpGet(configUrl);
    requestStarted = true;
    requestEnded = false;
    while (!req.Finished()) yield();
    if (req.ResponseCode() != 200) {
        warn('getting plugin enabled status: code: ' + req.ResponseCode() + '; error: ' + req.Error() + '; body: ' + req.String());
        return RetryGetStatus(2000);
    }
    requestEnded = true;
    try {
        auto j = Json::Parse(req.String());
        auto myVer = Meta::ExecutingPlugin().Version;
        return j[myVer].GetType() != Json::Type::Object ? false : j[myVer].HasKey(TmGameVersion);
    } catch {
        warn("exception: " + getExceptionInfo());
        return RetryGetStatus(2000);
    }
}
uint64 GhostInputWithoutPulse(uint64 states) {
    return states & ~(uint64(0x7F) << 27);
}
bool GPSScrubbing_Active() {
    if (GetApp().RootMap is null) {
        _lastMapMwIdVal = 0;
        _lastMapHasGPSCheck = false;
        _SetActiveClip(null);
    } else if (GetApp().RootMap.Id.Value != _lastMapMwIdVal) {
        _lastMapMwIdVal = GetApp().RootMap.Id.Value;
        _lastMapAuthorTime = GetApp().RootMap.TMObjective_AuthorTime;
        _lastMapHasGPSCheck = CanFindInGameMTForGPS(GetApp().RootMap.ClipGroupInGame);
    }
    if (!S_EnableGPSScrubbing || !_lastMapHasGPSCheck || !IsPlayerDriving()) return false;
    auto clipPlayer = GetCurrPgMediaClipPlayer(GetApp());
    if (clipPlayer is null || clipPlayer.Clip is null) return false;
    if (Dev::GetOffsetFloat(clipPlayer, O_GHOSTCLIPPLAYER_TIME_SPEED_3) == 0.0) {
        _SetActiveClip(null);
        return false;
    }
    if (clipPlayer.Clip is _activeClip) return _lastActiveClipWasGPS;
    _SetActiveClip(clipPlayer.Clip);
    return _lastActiveClipWasGPS;
}
void InitGP() {
    yield(3);
    while (GetApp().PlaygroundScript is null) yield();
    _OnEnabledOrStart();
    startnew(WatchAndRemoveFadeOut);
    trace('init done');
    g_Initialized = true;
}
void Initialize() {
    if (hasDoneInit) return;
    hasDoneInit = isLoading = true;
    if (!IO::FolderExists(GHOSTS_DIR)) IO::CreateFolder(GHOSTS_DIR);
    PopulateFromFile(Logins, LoginsArr, CACHE_LOGINS_FILE);
    PopulateFromFile(Favorites, FavoritesArr, CACHE_FAVORITES_FILE, true);
    PopulateFromFile(Ghosts, GhostsArr, INDEX_GHOSTS_FILE);
    PopulateFromFile(Maps, MapsArr, IO::FromStorageFolder("maps.jsons"));
    for (uint i = 0; i < LoginsArr.Length; i++) {
        string login = LoginsArr[i]['key'];
        auto names = LoginsArr[i]['names'].GetKeys();
        for (uint n = 0; n < names.Length; n++) {
            string name = names[n];
            LoginNames[login + name] = true;
        }
    }
    if (server is null) {
        @server = HttpServer("127.0.0.1", 29907);
        if (server.state != ServerState::NotStarted) throw("Cannot start HTTP server twice.");
        @server.socket = Net::Socket();
        log_info("Starting server: " + server.host + ":" + server.port);
        if (!server.socket.Listen(server.host, server.port)) {
            log_warn('HttpServer terminated with error: failed to start listening');
            server.state = ServerState::Error;
            try {
                server.socket.Close();
            } catch { }
            @server.socket = null;
        } else {
            server.state = ServerState::Running;
            log_info("Server running.");
            startnew(CoroutineFunc(server.AcceptConnections));
        }
    }
    isLoading = false;
}
bool IsGhostLoaded(Json::Value@ j) {
    int time = int(j['time']);
    auto mgr = Get(GetApp());
    for (uint i = 0; i < mgr.Ghosts.Length; i++) {
        auto gm = mgr.Ghosts[i].GhostModel;
        if (int(gm.RaceTime) == time && gm.GhostNickname == j['name']) return true;
    }
    return false;
}
bool IsPlayerDriving() {
    auto cp = cast<CSmArenaClient>(GetApp().CurrentPlayground);
    if (cp is null || cp.GameTerminals.Length == 0) return false;
    if (cp.GameTerminals[0].UISequence_Current == SGamePlaygroundUIConfig::EUISequence::Finish) return true;
    return cp.GameTerminals[0].UISequence_Current != SGamePlaygroundUIConfig::EUISequence::Playing || cp.GameTerminals[0].GUIPlayer is null || cp.GameTerminals[0].ControlledPlayer is null ? false : cp.GameTerminals[0].GUIPlayer is cp.GameTerminals[0].ControlledPlayer;
}
bool IsSpectatingGhost(CGamePlaygroundScript@ ps = null) {
    if (ps is null) {
        @ps = GetApp().PlaygroundScript;
        if (ps is null) return false;
    }
    return ps.UIManager is null ? false : ps.UIManager.UIAll.ForceSpectator;
}
bool IsTimerUnlocked(CSmArenaRulesMode@ ps) {
    return ps is null ? false : ps.Now >= 0x2000000;
}
void LoadGhostAsync(ref@ r) {
    auto args = cast<string[]>(r);
    LoadGhostFromUrl(args[0], args[1]);
}
void LoadGhostFromUrl(const string&in filename, const string&in url) {
    auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
    auto task = ps.DataFileMgr.Ghost_Download(filename, url);
    WaitAndClearTaskLater(task, ps.DataFileMgr);
    if (task.HasFailed || !task.HasSucceeded) {
        log_warn('Ghost_Download failed: ' + task.ErrorCode + ", " + task.ErrorType + ", " + task.ErrorDescription);
        LoadingGhosts_GhostError(1);
        return;
    }
    MwId instId = ps.GhostMgr.Ghost_Add(task.Ghost, S_UseGhostLayer);
    print('Instance ID: ' + instId.GetName() + " / " + Text::Format("%08x", instId.Value));
    LoadingGhosts_NbDone++;
}
void LoadGhostOfPlayer(const string&in wsid, const string&in uid, const string&in name = "") {
    LoadingGhosts_Loading++;
    LoadingGhosts_NbTotal++;
    auto recs = GetMapPlayerListRecordList({ wsid }, uid);
    if (recs is null || recs.Length == 0) {
        NotifyWarning("Could not load ghost of " + (name.Length > 0 ? name : wsid) + ". (It might not exist.)");
        LoadingGhosts_GhostError(1);
    } else LoadGhostFromUrl(recs[0].FileName, recs[0].ReplayUrl);
    startnew(_LoadingDoneCoro);
}
void LoadGhostOfPlayers(string[]@ wsids, const string&in uid) {
    LoadingGhosts_Loading++;
    LoadingGhosts_NbTotal += wsids.Length;
    log_trace('Getting ghosts for ' + wsids.Length + ' players');
    auto recs = GetMapPlayerListRecordList(wsids, uid);
    if (recs is null || recs.Length == 0) {
        NotifyWarning("Could not load ghosts for " + Text::Join(wsids, ', '));
        LoadingGhosts_GhostError(wsids.Length);
    } else {
        log_trace('Found ' + recs.Length + ' ghosts for ' + wsids.Length + ' players');
        LoadGhostsAsync(recs);
    }
    startnew(_LoadingDoneCoro);
}
void LoadGhostsAsync(CMapRecord@[]@ recs) {
    awaitable@[] coros;
    for (uint i = 0; i < recs.Length; i++) coros.InsertLast(startnew(LoadGhostAsync, array<string> = { string(recs[i].FileName), recs[i].ReplayUrl }));
    await(coros);
}
void LoadGhostsNear(uint time, uint nbGhosts) {
    isLoadingGhosts = true;
    startnew(_LoadGhostsNear, array<uint> = { time, nbGhosts });
}
void LoadingGhosts_GhostError(uint nbGhosts) {
    LoadingGhosts_NbError += nbGhosts;
    LoadingGhosts_NbTotal -= nbGhosts;
}
void log_debug(const string&in msg) {
    if (S_LogLevel >= LogLevel::Debug) trace("[DEBUG] " + msg);
}
void log_info(const string&in msg) {
    if (S_LogLevel >= LogLevel::Info) print("[INFO] " + msg);
}
void log_trace(const string&in msg) {
    if (S_LogLevel >= LogLevel::Trace) trace("[TRACE] " + msg);
}
void log_warn(const string&in msg) {
    if (S_LogLevel >= LogLevel::Warning) warn("[WARNING] " + msg);
}
void Loop_BeforeScripts() {
    auto app = cast<CGameManiaPlanet>(GetApp());
    while (true) {
        if (scrubberMgr !is null && Dev::GetOffsetUint32(app, O_GAMECTNAPP_BACKTOMENUCALLED) > 0) {
            log_warn("Unpausing ghosts because IsBackToMenuRequested(app) == true");
            scrubberMgr.ResetAll();
            while (Dev::GetOffsetUint32(app, O_GAMECTNAPP_BACKTOMENUCALLED) > 0) yield();
        }
        yield();
    }
}
void ManuallyAdvanceScrubberAfterAutoUnlock() {
    if (_MASAAU_Running) return;
    _MASAAU_Running = true;
    yield(5);
    _MASAAU_Running = false;
    if (scrubberMgr is null) return;
    _MASAAU_Running = true;
    double startProg = scrubberMgr.pauseAt;
    double prog = 0.0;
    scrubberMgr.SetProgress(prog);
    uint i = 0;
    for (; i < 100; i++) {
        yield();
        if (scrubberMgr is null) return;
        if (scrubberMgr.pauseAt > 200.0 && scrubberMgr.pauseAt > prog && scrubberMgr.pauseAt != startProg) break;
        UpdateMaxScrubberTime();
        scrubberMgr.SetProgress((prog += g_DT), false);
        if (i > 20 && prog > 1000.0) break;
    }
    _MASAAU_Running = false;
}
void MapCoro() {
    s_currMap = GetApp().RootMap is null ? "" : GetApp().RootMap.EdChallengeId;
    string uid;
    while (true) {
        sleep(273);
        uid = GetApp().RootMap is null ? "" : GetApp().RootMap.EdChallengeId;
        if (s_currMap == uid) continue;
        s_currMap = uid;
        lastSpectatedGhostRaceTime = 0;
        lastLoadedGhostRaceTime = 0;
        maxTime = 0.;
        if (s_currMap.Length > 0) @g_GhostFinder = GhostFinder();
        if (tabs is null) return;
        for (uint i = 0; i < tabs.Length; i++) tabs[i].OnMapChange();
        if (scrubberMgr is null) return;
        scrubberMgr.ResetAll();
        Unapply();
    }
}
bool MatchFilter(const string&in filter, const string&in text) {
    return filter.Length == 0 || text.ToLower().Contains(filter);
}
void ML_PG_Callback(ref@ r) {
    if (scrubberMgr !is null && GetApp().CurrentPlayground !is null && GetApp().PlaygroundScript !is null) scrubberMgr.Update();
}
void Notify(const string&in msg) {
    UI::ShowNotification(Meta::ExecutingPlugin().Name, msg);
    trace("Notified: " + msg);
}
void NotifyError(const string&in msg) {
    warn(msg);
    UI::ShowNotification(Meta::ExecutingPlugin().Name + ": Error", msg, vec4(.9, .3, .1, .3), 12000);
}
void NotifySuccess(const string&in msg) {
    UI::ShowNotification(Meta::ExecutingPlugin().Name, msg, vec4(.4, .7, .1, .3), 12000);
    trace("Notified: " + msg);
}
void NotifyWarning(const string&in msg, const int time = 12000) {
    warn(msg);
    UI::ShowNotification(Meta::ExecutingPlugin().Name + ": Warning", msg, vec4(.7, .4, .1, .3), time);
}
void OnUpdatedGpsScrubbingSetting() {
    Hook_UpdateMediatrackerClipCurrentTime.SetApplied(S_EnableGPSScrubbing);
    if (!S_EnableGPSScrubbing) _SetActiveClip(null);
}
void PauseClipPlayers(NGameGhostClips_SMgr@ mgr, float currTime) {
    SetGhostClipPlayerPaused(GetMainClipPlayer(mgr), currTime);
    SetGhostClipPlayerPaused(GetPBClipPlayer(mgr), currTime);
}
void PopulateFromFile(dictionary@ d, Json::Value@[]@ arr, const string&in path, bool checkRemoved = false) {
    if (!IO::FileExists(path)) return;
    IO::File f(path, IO::FileMode::Read);
    while (!f.EOF()) {
        auto l = f.ReadLine().Trim();
        if (l.Length == 0) continue;
        auto j = Json::Parse(l);
        string key = string(j['key']);
        if (d.Exists(key)) @arr[int(d[key])] = j;
        else {
            d[key] = arr.Length;
            arr.InsertLast(j);
        }
    }
}
MemoryBuffer@ ReadGhost(const string&in key) {
    auto fname = GetGhostFilename(key);
    if (!IO::FileExists(fname) && IO::FileExists(fname.Replace('.ghost.gbx', '.replay.gbx'))) fname = fname.Replace('.ghost.gbx', '.replay.gbx');
    IO::File f(fname, IO::FileMode::Read);
    return f.Read(f.Size());
}
void RenderKey(const vec2&in pos, const vec2&in size, const string&in text, float value, int fillDir = 0, bool drawPct = false) {
    vec4 borderColor = Setting_Keyboard_BorderColor;
    if (fillDir == 0) borderColor.w *= Math::Abs(value) > 0.1f ? 1.0f : Setting_Keyboard_InactiveAlpha;
    else borderColor.w *= Math::Lerp(Setting_Keyboard_InactiveAlpha, 1.0f, value);
    nvg::BeginPath();
    nvg::StrokeWidth(Setting_Keyboard_BorderWidth);
    switch (Setting_Keyboard_Shape) {
        case KeyboardShape::Rectangle:
        case KeyboardShape::Compact:
            nvg::RoundedRect(pos.x, pos.y, size.x, size.y, Setting_Keyboard_BorderRadius);
            break;
        case KeyboardShape::Ellipse:
            nvg::Ellipse(pos + size / 2, size.x / 2, size.y / 2);
    }
    nvg::FillColor(Setting_Keyboard_EmptyFillColor);
    nvg::Fill();
    if (fillDir == 0) {
        if (Math::Abs(value) > 0.1f) {
            nvg::FillColor(Setting_Keyboard_FillColor);
            nvg::Fill();
        }
    } else if (value > 0) {
        if (fillDir == -1) {
            float valueWidth = value * size.x;
            nvg::Scissor(size.x - valueWidth, pos.y, valueWidth, size.y);
        } else if (fillDir == 1) {
            float valueWidth = value * size.x;
            nvg::Scissor(pos.x, pos.y, valueWidth, size.y);
        }
        nvg::FillColor(Setting_Keyboard_FillColor);
        nvg::Fill();
        nvg::ResetScissor();
    }
    nvg::StrokeColor(borderColor);
    nvg::Stroke();
    drawPct = drawPct && value > 0.005 && value < 0.995;
    auto fontSize = size.x / (drawPct ? 4.0 : 2.0);
    nvg::BeginPath();
    nvg::FontFace(g_NvgFont);
    nvg::FontSize(fontSize);
    nvg::FillColor(borderColor);
    nvg::TextAlign(nvg::Align::Middle | nvg::Align::Center);
    nvg::TextBox(pos.x, pos.y + size.y / 2, size.x, drawPct ? Text::Format("%.0f%%", value * 100.) : text);
}
bool RetryGetStatus(uint delay) {
    trace('retrying GetStatusFromOpenplanet in ' + delay + ' ms');
    sleep(delay);
    retries++;
    if (retries > 5) {
        warn('not retying anymore, too many failures.');
        return false;
    }
    trace('retrying...');
    return GetStatusFromOpenplanet();
}
void SaveFavoriteToCache(Json::Value@ j) {
    IO::File f(CACHE_FAVORITES_FILE, IO::FileMode::Append);
    f.WriteLine(Json::Write(j));
    f.Close();
}
void SendEvent_TMGame_Record_Toggle(const string&in wsid) {
    MLHook::Queue_SH_SendCustomEvent("TMGame_Record_ToggleGhost", {wsid});
}
void SetCurrentGhostValues() {
    auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
    if (ps is null) return;
    trace('Setting current ghost values (if non null)');
    auto mgr = Get(GetApp());
    if (mgr is null) return;
    auto maxTime = GetMaxGhostDuration(mgr);
    lastSpectatedGhostRaceTime = maxTime;
    lastLoadedGhostRaceTime = maxTime;
    lastSetStartTime = GetCurrentGhostTime(mgr);
    trace('Set current ghost values: ' + lastSetStartTime + ' / ' + lastSpectatedGhostRaceTime);
    if (IsSpectatingGhost()) {
        lastSpectatedGhostInstanceId = GetCurrentlySpecdGhostInstanceId(ps);
        auto g = GetGhostFromInstanceId(mgr, lastSpectatedGhostInstanceId.Value);
        if (g !is null) lastSpectatedGhostRaceTime = g.GhostModel.RaceTime;
    }
}
void SetEngineSoundVolumeDB(double volumeDb) {
    auto volumeDbF = Math::Clamp(float(volumeDb), -60., 0.);
    auto audio = GetApp().AudioPort;
    CAudioSourceEngine@ engineSource;
    for (uint i = 0; i < audio.Sources.Length; i++) if ((@engineSource = cast<CAudioSourceEngine>(audio.Sources[i])) !is null) engineSource.VolumedB = volumeDbF;
    auto wheelSurf = GetSoundSurf_CommonCarWheels();
    if (wheelSurf !is null) {
        if (defaultWheelSurfVolume < -999.0) defaultWheelSurfVolume = wheelSurf.VolumedB;
        wheelSurf.VolumedB = volumeDb + defaultWheelSurfVolume;
    }
    auto boostSound = GetSound_SpecialBoostLoop();
    if (boostSound !is null) {
        if (defaultSpecialBoostVolume < -999.0) defaultSpecialBoostVolume = boostSound.VolumedB;
        boostSound.VolumedB = volumeDb + defaultSpecialBoostVolume;
    }
}
void SetGhostClipPlayerPaused(CGameCtnMediaClipPlayer@ player, float timestamp) {
    if (player is null) return;
    auto _lastClipLength = Dev::GetOffsetFloat(player, O_GHOSTCLIPPLAYER_TOTAL_TIME);
    if (_lastClipLength > 0.0) lastClipLength = _lastClipLength;
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_CURR_TIME, timestamp);
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_CURR_TIME3, timestamp);
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_TOTAL_TIME, float(-100.0));
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_DO_MOTION_INTERP, uint8(0));
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_DO_DELTA_ADVANCE, uint8(0));
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_TIME_SPEED_3, float(1.0));
}
void SetGhostClipPlayerUnpaused(CGameCtnMediaClipPlayer@ player, float timestamp, float totalTime) {
    if (player is null) return;
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_CURR_TIME, timestamp);
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_CURR_TIME3, timestamp);
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_TOTAL_TIME, float(totalTime));
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_DO_MOTION_INTERP, uint8(1));
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_DO_DELTA_ADVANCE, uint8(0));
    Dev::SetOffset(player, O_GHOSTCLIPPLAYER_TIME_SPEED_3, uint32(0));
}
void SetGhostStartTimeNextFrameAfterUnlock() {
    yield();
    Call_Ghosts_SetStartTime(cast<CSmArenaRulesMode>(GetApp().PlaygroundScript), setGhostStartTimeNextFrame);
}
void SetGhostStartTimeToMatchPlayer() {
    auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
    auto cp = cast<CSmArenaClient>(GetApp().CurrentPlayground);
    if (ps is null || cp is null || cp.Players.Length == 0) return;
    if (cast<CSmPlayer>(cp.Players[0]) !is null) Call_Ghosts_SetStartTime(ps, -1);
}
void SetUpWindow() {
    auto bgCol = UI::GetStyleColor(UI::Col::WindowBg);
    auto frameBgCol = UI::GetStyleColor(UI::Col::FrameBg);
    auto frameABgCol = UI::GetStyleColor(UI::Col::FrameBgActive);
    auto frameHBgCol = UI::GetStyleColor(UI::Col::FrameBgHovered);
    bgCol.w *= S_ScrubberBgAlpha;
    frameBgCol.w *= S_ScrubberBgAlpha;
    frameHBgCol.w *= S_ScrubberBgAlpha;
    frameABgCol.w *= S_ScrubberBgAlpha;
    UI::PushStyleColor(UI::Col::WindowBg, bgCol);
    UI::PushStyleColor(UI::Col::Text, S_TextColor);
    UI::PushStyleColor(UI::Col::FrameBg, frameBgCol);
    UI::PushStyleColor(UI::Col::FrameBgActive, frameABgCol);
    UI::PushStyleColor(UI::Col::FrameBgHovered, frameHBgCol);
    UI::SetNextWindowSize(int(size.x), 0 /*int(size.y)*/, UI::Cond::Always);
    UI::SetNextWindowPos(int(pos.x), int(pos.y), UI::Cond::Always);
}
bool SortGhosts(const Json::Value@ const&in a, const Json::Value@ const&in b) {
    if (a is null) return false;
    if (b is null) return true;
    return (int(a['time']) - int(b['time'])) < 0;
}
void TextATFP(const string&in text) {
    UI::AlignTextToFramePadding();
    UI::Text(text);
}
void Unapply() {
    if (!EngineSounds_applied) return;
    if (setVolumePtr == 0) throw("setVolumePtr == 0");
    Dev::Patch(setVolumePtr, setVolumeOrigBytes);
    EngineSounds_applied = false;
    SetEngineSoundVolumeDB(0.0);
}
void Unload() {
    if (!GameVersionSafe) return;
    trace('unloading ghosts++ #1 paused');
    if (scrubberMgr !is null) scrubberMgr.ResetAll();
    trace('unloading ghosts++ #2 mlhook');
    MLHook::UnregisterMLHooksAndRemoveInjectedML();
    trace('unloading ghosts++ #3 done');
    Unapply();
    for (uint i = 0; i < unapplyHookFns.Length; i++) unapplyHookFns[i]();
}
void UnlockPlaygroundTimer(CSmArenaRulesMode @ps) {
    if (IsTimerUnlocked(ps)) return;
    auto cp = cast<CSmArenaClient>(GetApp().CurrentPlayground);
    if (ps is null || cp is null || GetApp().Editor !is null || GetApp().PlaygroundScript is null) return;
    auto ghostTime = ps.Now - Math::Max(0, lastSetStartTime);
    uint newNow = ps.Now + 0x2000000;
    Dev::SetOffset(cp, GetOffset("CSmArenaClient", "PredictionSmooth") + 0x14, newNow);
    if (int(ps.StartTime) >= 0) {
        if (ps.StartTime < 0x2000000) ps.StartTime += 0x2000000;
        setGhostStartTimeNextFrame = newNow - ghostTime;
        startnew(SetGhostStartTimeNextFrameAfterUnlock);
    }
}
void Update_ML_SetGhostLoaded(const string&in wsid) {
    if (ghostWsidsLoading.Exists(wsid)) ghostWsidsLoading.Delete(wsid);
    ghostWsidsLoaded[wsid] = true;
    MLHook::Queue_MessageManialinkPlayground("SetFocusedRecord", { "SetGhostLoaded", wsid });
}
void Update_ML_SetGhostLoading(const string&in wsid) {
    if (ghostWsidsLoaded.Exists(wsid)) ghostWsidsLoaded.Delete(wsid);
    ghostWsidsLoading[wsid] = true;
    MLHook::Queue_MessageManialinkPlayground("SetFocusedRecord", { "SetGhostLoading", wsid });
}
void Update_ML_SetGhostUnloaded(const string&in wsid) {
    if (ghostWsidsLoaded.Exists(wsid)) ghostWsidsLoaded.Delete(wsid);
    MLHook::Queue_MessageManialinkPlayground("SetFocusedRecord", {"SetGhostUnloaded", wsid});
}
void Update_ML_SyncAll() {
    ghostWsidsLoaded.DeleteAll();
    auto mgr = Get(GetApp());
    if (mgr is null) return;
    for (uint i = 0; i < mgr.Ghosts.Length; i++) {
        auto g = mgr.Ghosts[i].GhostModel;
        if (!g.GhostNickname.StartsWith("$")) ghostWsidsLoaded[NadeoServices::LoginToAccountId(g.GhostLogin)] = true;
    }
    auto wsids = ghostWsidsLoaded.GetKeys();
    for (uint i = 0; i < wsids.Length; i++) Update_ML_SetGhostLoaded(wsids[i]);
}
double UpdateMaxScrubberTime(CSmArenaRulesMode@ ps = null, bool resetBeforeUpdate = false) {
    maxTime = resetBeforeUpdate ? 0.0 : Math::Max(Math::Max(maxTime, lastSpectatedGhostRaceTime + 60), lastLoadedGhostRaceTime + 60);
    if (ps !is null && IsSpectatingGhost()) UnlockPlaygroundTimer(ps);
    return maxTime;
}
void WaitAndClearTaskLater(CWebServicesTaskResult@ task, CMwNod@ owner) {
    while (task.IsProcessing) yield();
    tasksToClear.InsertLast(ClearTask(task, owner));
}
void warn_every_60_s(const string&in msg) {
    if (warnTracker is null) return;
    if (warnTracker.Exists(msg)) {
        if (Time::Now - uint(warnTracker[msg]) < 60000) return;
    } else NotifyWarning(msg);
    warnTracker[msg] = Time::Now;
    warn(msg);
}
void WatchAndRemoveFadeOut() {
    auto app = GetApp();
    while (true) {
        do yield();
        while (app.PlaygroundScript is null || app.Network.ClientManiaAppPlayground is null || app.Network.ClientManiaAppPlayground.UILayers.Length < 5);
        sleep(1000);
        if (app.Network.ClientManiaAppPlayground is null) continue;
        for (uint i = 0; i < app.Network.ClientManiaAppPlayground.UILayers.Length; i++) {
            auto qf = cast<CGameManialinkQuad>(app.Network.ClientManiaAppPlayground.UILayers[i].LocalPage.GetFirstChild("quad-fade"));
            if (qf !is null) qf.Size = vec2(0, 0);
        }
        string uid = app.RootMap.EdChallengeId;
        while (app.RootMap !is null && uid == app.RootMap.EdChallengeId) yield();
    }
}
bool Within(vec2&in pos, vec4&in rect) {
    return pos.x >= rect.x && pos.x < (rect.x + rect.z) && pos.y >= rect.y && pos.y < (rect.y + rect.w);
}
bool _CGSHPI_CloseInGameMenu(CMwStack&in stack) {
    if (stack.CurrentEnum(0) == int(CGameScriptHandlerPlaygroundInterface::EInGameMenuResult::Quit) && scrubberMgr !is null && !scrubberMgr.unpausedFlag) {
        scrubberMgr.ResetAll();
        log_trace("Reset paused scrubber due to exit map");
    }
    return true;
}
bool _Ghost_Add(CMwStack&in stack, CMwNod@) {
    auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
    if (ps is null || ps.Now < 1000) return true;
    if (scrubberMgr !is null && !scrubberMgr.unpausedFlag) {
        scrubberMgr.DoUnpause();
        log_trace("Starting DoPause soon b/c adding ghost");
        startnew(CoroutineFunc(scrubberMgr.DoPause));
    }
    if (ps !is null) {
        auto ghost = cast<CGameGhostScript>(stack.CurrentNod(1));
        if (ghost !is null) {
            startnew(_CheckForNameToAddSoon, array<string> = { ghost.Nickname, tostring(ghost.Result.Time) });
            lastLoadedGhostRaceTime = ghost.Result.Time;
        }
    }
    startnew(Update_ML_SyncAll);
    return true;
}
bool _Ghost_AddWaypointSynced(CMwStack&in) {
    if (scrubberMgr !is null && !scrubberMgr.unpausedFlag) {
        scrubberMgr.DoUnpause();
        log_trace("Starting DoPause soon b/c _Ghost_AddWaypointSynced");
        startnew(CoroutineFunc(scrubberMgr.DoPause));
    }
    return true;
}
bool _Ghost_Remove(CMwStack&in) {
    if (scrubberMgr !is null && !scrubberMgr.unpausedFlag) {
        scrubberMgr.DoUnpause();
        log_trace("Starting DoPause soon b/c _Ghost_Remove");
        startnew(CoroutineFunc(scrubberMgr.DoPause));
    }
    startnew(Update_ML_SyncAll);
    allowSetStartTimeNow_BeforeEq = Time::Now + 100;
    return true;
}
bool _Ghost_RemoveAll(CMwStack&in) {
    if (scrubberMgr !is null && !scrubberMgr.unpausedFlag) {
        scrubberMgr.DoUnpause();
        log_trace("Starting DoPause soon b/c _Ghost_RemoveAll");
        startnew(CoroutineFunc(scrubberMgr.DoPause));
    }
    return true;
}
bool _Ghosts_SetStartTime(CMwStack&in stack, CMwNod@ nod) {
    auto ghostStartTime = stack.CurrentInt(0);
    auto ps = cast<CSmArenaRulesMode>(nod);
    if (g_BlockAllGhostsSetTimeNow && IsSpectatingGhost() && Time::Now > allowSetStartTimeNow_BeforeEq) {
        bool isNearlyNow = ghostStartTime == int(ps.Now) - 1;
        if (ghostStartTime == int(ps.Now) || isNearlyNow) {
            warn("blocking ghost SetStartTime Now" + (isNearlyNow ? "-1" : ""));
            lastBlockedSetStartTimeNow = Time::Now;
            return false;
        }
    }
    if (g_BlockNextGhostsSetTimeAny && Time::Now > allowSetStartTimeNow_BeforeEq) {
        warn("blocking ghost SetStartTime any: " + ghostStartTime);
        g_BlockNextGhostsSetTimeAny = false;
        return false;
    }
    lastSetStartTime = ghostStartTime;
    lastGhostsStartOrSpawnTime = ghostStartTime;
    return true;
}
bool _RespawnPlayer(CMwStack&in) {
    log_warn("RespawnPlayer: resetting scrubber state");
    if (scrubberMgr !is null) scrubberMgr.ResetAll();
    return true;
}
bool _SpawnPlayer(CMwStack&in, CMwNod@ nod) {
    auto pg = cast<CSmArenaRulesMode>(nod);
    if (pg !is null) {
        lastSpawnTime = pg.Now;
        lastGhostsStartOrSpawnTime = lastSpawnTime;
    }
    if (g_BlockNextSpawnPlayer) {
        log_warn("Blocking spawn player");
        g_BlockNextSpawnPlayer = false;
        return false;
    }
    log_warn("SpawnPlayer: resetting scrubber state");
    if (scrubberMgr !is null) scrubberMgr.ResetAll();
    startnew(CoroutineFunc(scrubberMgr.ResetAll));
    startnew(SetGhostStartTimeToMatchPlayer);
    return true;
}
bool _Spectator_SetForcedTarget_Ghost(CMwStack&in stack, CMwNod@ nod) {
    if (lastBlockedSetStartTimeNow + 25 >= Time::Now && IsSpectatingGhost()) {
        log_trace("blocking SetForcedTarget_Ghost due to blocked SetStartTime Now");
        return false;
    }
    auto ghostInstId = stack.CurrentId(0);
    if (lastSpectatedGhostInstanceId.Value == ghostInstId.Value) {
        auto uiAll = cast<CGamePlaygroundUIConfig>(nod);
        if (uiAll !is null) uiAll.SpectatorForceCameraType = lastSetForcedCamera;
    }
    auto mgr = Get(GetApp());
    auto ghost = mgr is null ? null : GetGhostFromInstanceId(mgr, ghostInstId.Value);
    if (ghost !is null) log_trace('SetForcedTarget_Ghost: ' + (ghost is null ? "null" : string(ghost.GhostModel.GhostNickname)) + " / InstanceId: " + Text::Format("#%08x", lastSpectatedGhostInstanceId.Value) + " / RaceTime: " + lastSpectatedGhostRaceTime);
    else log_info("SetForcedTarget_Ghost called for a ghost that does not exist; inst id: " + Text::Format("#%08x", ghostInstId.Value));
    lastSpectatedGhostInstanceId = ghostInstId;
    lastSpectatedGhostRaceTime = ghost is null ? 0 : ghost.GhostModel.RaceTime;
    g_SaveGhostTab.StartWatchGhostsLoopLoop();
    if (lastSpectatedGhostRaceTime > 0 && !S_SuppressUnlockTimelinePrompt) {
        auto ps = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
        if (ps !is null && !IsTimerUnlocked(ps) && lastSpectatedGhostRaceTime >= 90000 && lastSpectatedGhostRaceTime >= ps.Now + 30000) g_ShowUnlockTimerPrompt = true;
    }
    return true;
}
void _OnCameraUpdatePos(uint64 rdx) {
    auto pg = cast<CSmArenaRulesMode>(GetApp().PlaygroundScript);
    if (pg is null || scrubberMgr is null || !IsSpectatingGhost(pg)) return;
    if (rdx < 0x0FFFFFFF) {
        warn_every_60_s("Very low pointer value: " + Text::FormatPointer(rdx));
        return;
    }
    auto mgr = Get(GetApp());
    if (pg is null || mgr is null) return;
    auto entId = Ghosts_PP::GetGhostVisEntityId(GetGhostFromInstanceId(mgr, GetCurrentlySpecdGhostInstanceId(pg)));
    if (entId == 0x0FF00000) {
        if (Math::Abs(lastLoc.tx * lastLoc.ty * lastLoc.tz) > 0.0001) {
            Dev::Write(rdx, lastLoc);
            Dev::Write(rdx + 0x30, lastFov);
        }
    } else if (entId & 0x04000000 != 0) {
        lastLoc = Dev::ReadIso4(rdx);
        lastFov = Dev::ReadVec2(rdx + 0x30);
    } else warn_every_60_s("CameraPolish: entId is not valid: " + Text::Format("%08x", entId));
}
void After_UpdateMTClipCurrTime(CMwNod@ rbx) {
    if (!GPSScrubbing_Active() || !_hasClipTimeToSet) return;
    if (rbx is null) warn("rbx null");
    auto clipPlayer = cast<CGameCtnMediaClipPlayer>(rbx);
    if (clipPlayer is null) warn("clipPlayer null");
    _hasClipTimeToSet = false;
    Dev::SetOffset(clipPlayer, O_GHOSTCLIPPLAYER_CURR_TIME3, _clipTimeToSet);
}
namespace Ghosts_PP {
    void Call_Ghosts_SetStartTime(CSmArenaRulesMode@ ps, uint startTime) {
        ::Call_Ghosts_SetStartTime(ps, startTime);
    }
    CGameCtnGhost@[]@ GetCurrentGhosts(CGameCtnApp@ app) {
        auto mgr = Get(app);
        if (mgr is null) return null;
        CGameCtnGhost@[] ghosts;
        for (uint i = 0; i < mgr.Ghosts.Length; i++) ghosts.InsertLast(mgr.Ghosts[i].GhostModel);
        return ghosts;
    }
    NGameGhostClips_SClipPlayerGhost@ GetGhostFromInstanceId(CGameCtnApp@ app, uint instanceId) {
        auto mgr = Get(app);
        return mgr is null ? null : ::GetGhostFromInstanceId(mgr, instanceId);
    }
    CheckpointIxTime@[]@ GetGhostCheckpoints(CGameCtnGhost@ ghost) {
        CheckpointIxTime@[] ret;
        auto cps = DGameCtnGhost(ghost).Checkpoints;
        for (uint i = 0; i < cps.Length; i++) {
            auto cp = cps.GetCP(i);
            ret.InsertLast(CheckpointIxTime(uint(cp.cpIndex), int64(cp.cpTime)));
        }
        return ret;
    }
    IInputChange@[]@ GetGhostInputData(CGameCtnGhost@ ghost) {
        GhostInputsParser parser(ghost);
        while (parser.tickIx < parser.ticks) parser.ParseTick();
        auto data = parser.inputs;
        auto ret = array<IInputChange@>(data.Length);
        for (uint i = 0; i < data.Length; i++) ret.InsertLast(data[i]);
        return ret;
    }
    IInputChange@[]@ GetGhostInputDataAsync(CGameCtnGhost@ ghost, int budgetMs) {
        GhostInputsParser parser(ghost);
        while (parser.tickIx < parser.ticks) {
            if (parser.ParseChunk(budgetMs)) break;
            yield();
        }
        auto ret = array<IInputChange@>(parser.inputs.Length);
        auto @data = parser.inputs;
        for (uint i = 0; i < data.Length; i++) ret.InsertLast(data[i]);
        return ret;
    }
    uint GetGhostVisEntityId(NGameGhostClips_SClipPlayerGhost@ g) {
        return (g is null) ? 0x0FF00000 : ::Dev::GetOffsetUint32(g, 0x0);
    }
    NGameGhostClips_SClipPlayerGhost@ GetLaunchedCpGhost(NGameGhostClips_SMgr@ mgr) {
        auto ix = GetLaunchedCpGhostIx(mgr);
        if (ix <= -1) return null;
        return mgr.Ghosts[ix];
    }
    int GetLaunchedCpGhostInstanceId(NGameGhostClips_SMgr@ mgr) {
        auto ix = GetLaunchedCpGhostIx(mgr);
        if (ix > -1) return int(GetInstanceIdAtIx(mgr, ix));
        return -1;
    }
    int GetLaunchedCpGhostIx(NGameGhostClips_SMgr@ mgr) {
        if (mgr is null) return -1;
        auto pbClip = GetPBClipPlayer(mgr);
        if (pbClip !is null && pbClip.Clip !is null && pbClip.Clip.Tracks.Length > 0) for (uint i = 0; i < mgr.Ghosts.Length; i++) if (mgr.Ghosts[i].Clip.Tracks[0] is pbClip.Clip.Tracks[0]) return int(i);
        return -1;
    }
    uint GetSpectatingGhostInstanceId(CGameCtnApp@ app) {
        return GetCurrentlySpecdGhostInstanceId(cast<CSmArenaRulesMode>(app.PlaygroundScript));
    }
    bool IsSpectatingGhost() {
        return ::IsSpectatingGhost();
    }
    namespace Dev {
        Json::Value@ GetWatchDebugState() {
            return null;
        }
    }
}
