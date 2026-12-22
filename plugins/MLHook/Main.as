const EventSource[] AllEventSources              = { EventSource::Any, EventSource::LayerCE, EventSource::PG_SendCE, EventSource::SH_SendCE, EventSource::PluginCE, EventSource::ML_SE, EventSource::MA_SE, EventSource::MAPG_SE, EventSource::InputSE, EventSource::PMT_SE };
const string        _EditorHookEventName         = "MLHook_Event_AngelScript_Editor_Trigger";
const string        _EventPrefix                 = "MLHook_Event_";
const string[]      EventSourceLegend            = { "Any or Unknown", "via LayerCustomEvent()", "via Playground.SendCustomEvent()", "via ScriptHandler.SendCustomEvent()", "via CGameEditorMainPlugin.SendPluginEvent()", "CGameManialinkScriptEvent via ScriptHandler.PendingEvents (note: possibly does not catch all events)", "CGameManiaAppScriptEvent via ManiaApp.PendingEvents (not working?)", "CGameManiaAppPlaygroundScriptEvent via ManiaAppPlayground.PendingEvents", "CInputScriptEvent via Input.PendingEvents", "CGameEditorPluginMapScriptEvent via PluginMapType.PendingEvents" };
const string        _MenuHookEventName           = "MLHook_Event_AngelScript_Menu_Trigger";
const string        MinimalManialinkPageCode     = "<script><!--\n\nmain() {\n  yield;\n}\n\n--></script>";
const string        ML_Setup_AttachId            = MLHook::GlobalPrefix + "AngelScript_CallBack";
const string        MLHook_DataInjectionAttachId = "MLHook_DataInjection";
const string        _PlaygroundHookEventName     = "MLHook_Event_AngelScript_PG_Trigger";
const string[]      versionsAlsoCompatible       = { "0.3.0", "0.3.1", "0.3.2", "0.3.3", "0.3.4", "0.4.0", "0.4.1", "0.4.2", "0.4.3", "0.4.4", "0.4.5", "0.4.6", "0.5.0", "0.5.1", "0.5.2", Meta::ExecutingPlugin().Version };
[Setting category="Demo"]                                                        bool Setting_DemoEnabled = false;
[Setting category="Logging" name="Pass logs from ML through to Openplanet logs"] bool S_PassThroughMLLogs = false;
[Setting hidden]                                                                 bool g_windowVisible     = false;  // layers browser
InjectionSpec@[]                        CMAP_CurrentInjections;
InjectionSpec@[]                        CMAP_InjectQueue;
LastChecker                             cmapChecker;
string                                  draftMLPage                 = MinimalManialinkPageCode;
InjectionSpec@[]                        Editor_CurrentInjections;
InjectionSpec@[]                        Editor_InjectQueue;
CustomEvent@[]                          Editor_SH_SCE_EventQueue;
CustomEvent@[]                          events;
dictionary                              eventSources;
dictionary                              eventTypes;
CustomEvent@[]                          f_events;
bool                                    f_invSource;
bool                                    f_invType;
EventSource                             f_source;
string                                  f_type;
bool                                    g_capturing                 = false;
bool                                    g_eventWindowVisible        = false;
bool                                    g_LogsWindowOpen            = false;
dictionary                              hooksByPlugin;
dictionary                              hooksByType;
LastChecker                             InputMgrChecker;
uint                                    lastEditorTime              = 0;
uint                                    lastEventCount              = 0;
uint                                    lastGameTime                = 0;
uint                                    lastMenuTime                = 0;
string[]                                logMsgsFromML;
LastChecker                             mcmaChecker;
InjectionSpec@[]                        Menu_CurrentInjections;
InjectionSpec@[]                        Menu_InjectQueue;
CustomEvent@[]                          Menu_SH_SCE_EventQueue;
PlaygroundMLExecutionPointFeed          _ML_Hook_Feed;
bool                                    noIntercept                 = false;
OutboundMessage@[]                      outboundEditorMLMessages;
OutboundMessage@[]                      outboundMenuMLMessages;
OutboundMessage@[]                      outboundMLMessages;
bool                                    panic                       = false;
MLHook::PendingEvent@[]                 pendingEvents;
CustomEvent@[]                          PG_SCE_EventQueue;
LastChecker                             PluginMapTypeChecker;
dictionary                              recentEventHashLookup;
CustomEvent@[]                          SH_SCE_EventQueue;
bool                                    shouldRouteLayerEvents      = true;
bool                                    shouldRoutePlaygroundEvents = false;
CGameEditorPluginMapLayerScriptHandler@ targetEditorSH;
LastChecker                             targetEditorSHChecker;
CGameManiaAppTitleLayerScriptHandler@   targetMenuSH;
LastChecker                             targetMenuSHChecker;
CSmArenaInterfaceManialinkScripHandler@ targetSH;
LastChecker                             targetSHChecker;
uint                                    totalEvents                 = 0;
CGameManiaAppPlayground@ get_cmap() {
    return GetApp().Network.ClientManiaAppPlayground;
}
bool get_manialinkEditorHooksSetUp() {
    if (PluginMapType is null) return false;
    for (uint i = 0; i < PluginMapType.UILayers.Length; i++)
        if (PluginMapType.UILayers[i].AttachId == ML_Setup_AttachId) {
            if (targetEditorSH is null) @targetEditorSH = cast<CGameEditorPluginMapLayerScriptHandler>(PluginMapType.UILayers[i].LocalPage.ScriptHandler);
            return true;
        }
    return false;
}
bool get_manialinkHooksSetUp() {
    if (cmap is null) return false;
    for (uint i = cmap.UILayers.Length - 1; i < cmap.UILayers.Length; i--)
        if (cmap.UILayers[i].AttachId == ML_Setup_AttachId) {
            if (targetSH is null) @targetSH = cast<CSmArenaInterfaceManialinkScripHandler>(cmap.UILayers[i].LocalPage.ScriptHandler);
            return true;
        }
    return false;
}
bool get_manialinkMenuHooksSetUp() {
    if (mcma is null) return false;
    for (uint i = 0; i < mcma.UILayers.Length; i++)
        if (mcma.UILayers[i].AttachId == ML_Setup_AttachId) {
            if (targetMenuSH is null) @targetMenuSH = cast<CGameManiaAppTitleLayerScriptHandler>(mcma.UILayers[i].LocalPage.ScriptHandler);
            return true;
        }
    return false;
}
CGameManiaAppTitle@ get_mcma() {
    return cast<CTrackMania>(GetApp()).MenuManager.MenuCustom_CurrentManiaApp;
}
CSmEditorPluginMapType@ get_PluginMapType() {
    auto editor = cast<CGameCtnEditorFree>(GetApp().Editor);
    if (editor is null) return null;
    return cast<CSmEditorPluginMapType>(editor.PluginMapType);
}
bool get_uiPopulated() {
    if (GetApp().LoadProgress.State == NGameLoadProgress::EState::Displayed || cmap is null || GetApp().CurrentPlayground is null) return false;
    if (cmap.UILayers.Length > 2) return true;
    if (GetApp().CurrentPlayground.UIConfigs.Length == 0) return false;
    return (GetApp().CurrentPlayground.UIConfigs[0].UILayers.Length > 0);
}
funcdef void SendEventF(CustomEvent@ event);
enum EventSource {
    Any = 0,
    LayerCE,    // LayerCustomEvent
    PG_SendCE,  // Playground.SendCustomEvent
    SH_SendCE,  // ScriptHandler.SendCustomEvent
    PluginCE,   // SendPluginEvent -> CGameManiaAppScriptEvent? (mb)
    ML_SE,      // CGameManialinkScriptEvent
    MA_SE,      // todo: CGameManiaAppScriptEvent
    MAPG_SE,    // todo: verify CGameManiaAppPlaygroundScriptEvent works
    InputSE,    // CInputScriptEvent
    PMT_SE,     // CGameEditorPluginMapScriptEvent
}
class CustomEvent {
    string                   annotation;
    MwFastBuffer<wstring>    data;
    CGameEditorPluginHandle@ handle;
    CGameUILayer@            layer;
    uint                     repeatCount = 0;
    string[]                 s_data;
    string                   s_data_csv;
    string                   s_final;
    string                   s_source;
    string                   s_source_clr;
    string                   s_type;
    EventSource              source = EventSource::Any;
    private uint             _time = Time::Stamp;
    wstring                  type;
    const string get_AnnoPrefix() {
        return (annotation.Length > 0 ? "[" + annotation + "] " : "");
    }
    const string get_SourceStr() {
        if (s_source.Length == 0) s_source = AnnoPrefix + tostring(source);
        return s_source;
    }
    const string get_SourceStrClr() {
        if (s_source_clr.Length == 0) s_source_clr = AnnoPrefix + EventSourceToString(source);
        return s_source_clr;
    }
    uint get_time() {
        return _time;
    }
    bool opEquals(const CustomEvent@ other) const {
        if (string(type) != string(other.type) || source != other.source || data.Length != other.data.Length) return false;
        for (uint i = 0; i < data.Length; i++) if (string(data[i]) != string(other.data[i])) return false;
        return true;
    }
    CustomEvent(const string&in type, string[]&in data = {}) {  // no source -- from angelscript code
        this.s_type = type;
        this.type = wstring(type);
        this.s_data = data;
        for (uint i = 0; i < data.Length; i++) this.data.Add(wstring(data[i]));
    }
    CustomEvent(wstring&in type, MwFastBuffer<wstring>&in data, EventSource&in source, const string&in annotation = "", CGameUILayer@ layer = null, CGameEditorPluginHandle@ handle = null) {  // must have a source, from a capture source
        this.type = wstring(type);
        this.s_type = string(type);
        this.source = source;
        this.s_data.Resize(data.Length);
        for (uint i = 0; i < data.Length; i++) {
            this.data.Add(data[i]);
            this.s_data[i] = string(data[i]);
        }
        this.annotation = annotation;
        @this.layer = layer;
        @this.handle = handle;
    }
    const string ToString(bool justData = false) {
        if (s_data_csv.Length == 0) {
            if (data.Length >= 0) {
                s_data_csv = "{";
                for (uint i = 0; i < s_data.Length; i++) s_data_csv += '"' + string(s_data[i]).Replace('"', '\\"') + (i < s_data.Length - 1 ? '", ' : '"');
                s_data_csv += "}";
            } else s_data_csv = "{}";
        }
        if (justData) return s_data_csv;
        if (s_final.Length == 0) {
            s_final = "CustomEvent(" + s_type + ", " + s_data_csv;
            if (source != EventSource::Any) s_final += ", Source=" + SourceStr;
            s_final += ")";
        }
        return s_final;
    }
}
class InjectionSpec {
    private string        _ExecPluginID;
    private CGameUILayer@ layer;
    private string        _ManialinkPage;
    private string        _PageUID;
    private bool          _replace = false;
    const string get_ExecPluginID() const {
        return _ExecPluginID;
    }
    CGameUILayer@ get_Layer() {
        return layer;
    }
    void set_Layer(CGameUILayer@ _layer) {
        @layer = _layer;
    }
    const string get_ManialinkPage() const {
        return _ManialinkPage;
    }
    const string get_PageUID() const {
        return _PageUID;
    }
    const bool get_replace() const {
        return _replace;
    }
    InjectionSpec(const string&in PageUID, const string&in ManialinkPage, const string&in ExecPluginID, bool replace = false) {
        this._PageUID = PageUID;
        this._ManialinkPage = '\n<manialink name="' + MLHook::GlobalPrefix + PageUID + '" version="3">\n' + ManialinkPage + "\n</manialink>";
        this._ExecPluginID = ExecPluginID;
        this._replace = replace;
        @this.layer = null;
    }
}
class LastChecker {
    string lastFinalEntryType;
    uint   lastLen = 0;
    void Reset() {
        lastLen = 0;
        lastFinalEntryType = "";
    }
    bool ShouldCheckAgain(uint length, const string&in finalEntryType) {
        return length != lastLen || lastFinalEntryType != finalEntryType;
    }
}
class OutboundMessage {
    private bool      _isNetwrite = false;
    private string[]@ _msgs;
    private string    _PageUID;
    private string    _queueName;
    bool get_IsNetwrite() {
        return _isNetwrite;
    }
    const string[] get_msgs() {
        return this._msgs;
    }
    const string get_PageUID() {
        return this._PageUID;
    }
    const string get_queueName() {
        return this._queueName;
    }
    const string get_QueueTypeAndName() {
        return (_isNetwrite ? "netwrite " : "") + "Text[][] " + _queueName;
    }
    OutboundMessage(const string&in PageUID, string[]&in msgs, bool isNetwrite = false) {
        this._queueName = (isNetwrite ? MLHook::NetQueuePrefix : MLHook::QueuePrefix) + PageUID;
        this._PageUID = PageUID;
        @this._msgs = msgs;
        this._isNetwrite = isNetwrite;
        for (uint i = 0; i < _msgs.Length; i++) _msgs[i] = Json::Write(_msgs[i]);
    }
}
class PlaygroundMLExecutionPointFeed : MLHook::MLFeed {
    PlaygroundMLExecutionPointFeed() {
        super("");
    }
    ref@ Preprocess(MwFastBuffer<wstring>&in data) override {
        return null;
    }
}
class StringAccumulator {
    bool     isNetwrite;
    string[] items;
    string   name;
    string   qFor;
    StringAccumulator(const string&in name, const string&in qFor, bool isNetwrite) {
        this.name = name;
        this.qFor = qFor;
        this.isNetwrite = isNetwrite;
    }
    void Add(const string&in item) {
        items.InsertLast(item);
    }
}
void Main() {
    Dev::InterceptProc("CGameManiaApp", "LayerCustomEvent", _LayerCustomEvent);
    Dev::InterceptProc("CGameManiaAppPlayground", "SendCustomEvent", _SendCustomEvent);
    Dev::InterceptProc("CGameManialinkScriptHandler", "SendCustomEvent", _SendCustomEventSH);
    Dev::InterceptProc("CGameEditorMainPlugin", "SendPluginEvent", _SendPluginEvent);
    Meta::StartWithRunContext(Meta::RunContext::AfterMainLoop, WatchForSetup);
    Meta::StartWithRunContext(Meta::RunContext::AfterMainLoop, SetUpMenu);
    Meta::StartWithRunContext(Meta::RunContext::AfterMainLoop, WatchForEditor);
    startnew(MainCoro);
    pendingEvents.Reserve(100);
    while (true) {
        yield();
        for (uint i = 0; i < pendingEvents.Length; i++) {
            auto hs = GetHooksByType(pendingEvents[i].type);
            if (hs !is null)
                for (uint j = 0; j < hs.Length; j++) {
                    uint startTime = Time::Now;
                    hs[j].OnEvent(pendingEvents[i]);
                    if (Time::Now - startTime > 1) {
                        warn("Event processing for hook of type " + hs[j].type + " took " + (Time::Now - startTime) + " ms! Removing the hook for performance reasons.");
                        UnregisterMLHook(hs[j]);
                        j--;
                    }
                }
        }
        pendingEvents = {};
    }
}
void OnDestroyed() {
    CMAP_InjectQueue = {};
    CMAP_CurrentInjections = {};
    if (cmap !is null) for (uint i = 0; i < cmap.UILayers.Length; i++) if (cmap.UILayers[i].AttachId.StartsWith(MLHook::GlobalPrefix)) CleanUpLayer(cmap.UILayers[i]);
}
void OnDisabled() {
    OnDestroyed();
}
void Render() {
    if (!Setting_DemoEnabled) return;
    if (UI::Begin("ML to AS Hook Demo", Setting_DemoEnabled, UI::WindowFlags::AlwaysAutoResize | UI::WindowFlags::NoCollapse)) {
        UI::Text("Manialink Hook Demo");
        UI::Separator();
        UI::Text("Add a selection of ghosts.");
        UI::Text("Note: this is done\\$5ad in AngelScript\\$z via .SendCustomEvent.");
        UI::Text("For best results, use TOTD for 23rd Sept 2022: \\$FC9Mi\\$FDBr\\$FEDro\\$FFFr\\$FC9W\\$FDBo\\$FEDrl\\$FFFd");
        if (!Permissions::PlayRecords()) UI::Text("\\$f51Demo UI requires club access since it spawns ghosts.");
        else {
            if (UI::Button("run ghost test")) RunGhostTest();
            if (UI::Button("run ghost test async")) startnew(RunGhostTest);
        }
        UI::Separator();
        UI::Text("In solo mode, e.g., campaign");
        if (UI::Button("change opponents")) MLHook::Queue_SH_SendCustomEvent("RaceMenuEvent_ChangeOpponents");
        if (UI::Button("save replay (only from menus where it's shown)")) MLHook::Queue_SH_SendCustomEvent("playmap-endracemenu-save-replay");
    }
    UI::End();
}
void RenderInterface() {
    if (g_LogsWindowOpen) {
        UI::SetNextWindowSize(500, 400, UI::Cond::FirstUseEver);
        if (UI::Begin("MLHook Logs", g_LogsWindowOpen)) {
            if (logMsgsFromML.Length == 0) UI::Text("No logs");
            else {
                UI::ListClipper clip(logMsgsFromML.Length);
                while (clip.Step()) for (int i = clip.DisplayStart; i < clip.DisplayEnd; i++) UI::Text(logMsgsFromML[i]);
            }
        }
        UI::End();
    }
#if SIG_DEVELOPER
    if (g_eventWindowVisible) {
        UI::SetNextWindowSize(1200, 500, UI::Cond::FirstUseEver);
        if (UI::Begin("Manialink Event Inspector", g_eventWindowVisible)) {
            g_capturing = UI::Checkbox("Capturing", g_capturing);
            UI::SameLine();
            if (UI::Button("Clear")) {
                events = {};
                recentEventHashLookup.DeleteAll();
                eventTypes.DeleteAll();
                eventSources.DeleteAll();
                totalEvents = 0;
                f_source = EventSource::Any;
                f_type = "";
                f_events = {};
                f_invSource = false;
                f_invType = false;
            }
            UI::SameLine();
            UI::Dummy(vec2(20.0f, 0.0f));
            UI::SameLine();
            vec2 cPos = UI::GetCursorPos();
            UI::TextWrapped("Source Legend:  CE = CustomEvent  |  MA = ManiaApp |  ML = Manialink  | SE = ScriptEvent  |  SH = ScriptHandler  |  [AS] = from Anglescript code.");
            UI::AlignTextToFramePadding();
            UI::SetCursorPos(UI::GetCursorPos() * vec2(0.0f, 1.0f) + cPos * vec2(1.0f, 0.0f));
            UI::Text("Types & Description: ");
            UI::SameLine();
            for (uint i = 0; i < AllEventSources.Length; i++) {
                if (i > 0) UI::SameLine();
                UI::Text(EventSourceToString(AllEventSources[i]));
                UI::SetTooltip(EventSourceLegend[i]);
            }
            UI::Dummy(vec2(0.0f, 2.0f));
            cPos = UI::GetCursorPos();
            UI::AlignTextToFramePadding();
            UI::Text("Filter Type: ");
            UI::SetCursorPos(cPos + vec2(100.0f, 0.0f));
            UI::SetNextItemWidth(200.0f);
            bool f_type_changed = false;
            f_type = UI::InputText("##f_type", f_type, f_type_changed);
            if (f_type_changed) startnew(UpdateFilter);
            UI::SameLine();
            if (UI::Button(Icons::Times + "##f_type")) {
                f_type = "";
                startnew(UpdateFilter);
            }
            UI::SameLine();
            UI::Checkbox(Icons::Exclamation + "##inv-type", f_invType);
            if (UI::IsItemClicked()) {
                f_invType = !f_invType;
                startnew(UpdateFilter);
            }
            UI::SetTooltip("Exclude matches");
            cPos = UI::GetCursorPos();
            UI::AlignTextToFramePadding();
            UI::Text("Filter Source: ");
            UI::SetCursorPos(cPos + vec2(100.0f, 0.0f));
            UI::SetNextItemWidth(200.0f);
            if (UI::BeginCombo("##f_source", f_source == EventSource::Any ? "<Any/All>" : EventSourceToString(f_source))) {
                if (UI::Selectable("<Any/All>", EventSource::Any == f_source)) {
                    f_source = EventSource::Any;
                    startnew(UpdateFilter);
                }
                for (uint i = 1; i < AllEventSources.Length; i++)
                    if (UI::Selectable(EventSourceToString(AllEventSources[i]), AllEventSources[i] == f_source)) {
                        f_source = AllEventSources[i];
                        startnew(UpdateFilter);
                    }
                UI::EndCombo();
            }
            UI::SameLine();
            if (UI::Button(Icons::Times + "##f_source")) {
                f_source = EventSource::Any;
                startnew(UpdateFilter);
            }
            UI::SameLine();
            UI::Checkbox(Icons::Exclamation + "##inv-source", f_invSource);
            if (UI::IsItemClicked()) {
                f_invSource = !f_invSource;
                startnew(UpdateFilter);
            }
            UI::SetTooltip("Exclude matches");
            if (UI::BeginTable("Events", 6, UI::TableFlags::Resizable | UI::TableFlags::ScrollY)) {
                UI::TableSetupColumn("Time", UI::TableColumnFlags::WidthFixed, 50.0f);
                UI::TableSetupColumn("Type", UI::TableColumnFlags::WidthFixed, 200.0f);
                UI::TableSetupColumn("Data", UI::TableColumnFlags::WidthStretch);
                UI::TableSetupColumn("Source", UI::TableColumnFlags::WidthFixed, 120.0f);
                UI::TableSetupColumn("Repeats", UI::TableColumnFlags::WidthFixed, 50.0f);
                UI::TableSetupColumn("Actions", UI::TableColumnFlags::WidthFixed, 230.0f);
                UI::TableHeadersRow();
                CustomEvent@[] events_ = f_source != EventSource::Any || f_type.Length > 0 ? f_events : events;
                UI::ListClipper clipper(events_.Length);
                while (clipper.Step()) {
                    for (int i = clipper.DisplayStart; i < clipper.DisplayEnd; i++) {
                        auto event = events_[events_.Length - i - 1];
                        UI::PushID(event);
                        UI::TableNextRow();
                        UI::TableNextColumn();
                        UI::Text(Time::Stamp - event.time + " s");
                        UI::TableNextColumn();
                        UI::Text(event.type);
                        UI::TableNextColumn();
                        UI::Text(event.ToString(true));
                        UI::TableNextColumn();
                        UI::Text(event.SourceStrClr);
                        UI::TableNextColumn();
                        if (event.repeatCount > 0) UI::Text("\\$d92" + event.repeatCount);
                        UI::TableNextColumn();
                        if (UI::Button(Icons::Clipboard + " Type")) IO::SetClipboard(event.type);
                        UI::SameLine();
                        if (UI::Button(Icons::Clipboard + " Data")) IO::SetClipboard(event.ToString(true));
                        UI::SameLine();
                        if (UI::Button(Icons::Clipboard + " All")) IO::SetClipboard(event.ToString());
                        MaybeDrawNodExplorerBtnFor("Layer", event.layer);
                        MaybeDrawNodExplorerBtnFor("Handle", event.handle);
                        if (event.layer !is null) {
                            UI::SameLine();
                            if (UI::Button(Icons::Cube + " Layer Nod")) ExploreNod(event.layer);
                            UI::SetTooltip("Opens the layer in the Nod Explorer\n\\$f91## Warning. Can crash the game if\nyou don't close the layer tab! ##\\$z");
                        }
                        UI::PopID();
                    }
                }
                UI::EndTable();
            }
        }
        UI::End();
    }
    if (g_windowVisible) {
        if (UI::Begin("UILayers Browser", g_windowVisible)) {
            UI::BeginTabBar("ui browser tabs", UI::TabBarFlags::None);
            if (UI::BeginTabItem("Main Menu")) {
                if (mcma is null) UI::Text("MenuCustom_CurrentManiaApp is null!\nThis is unexpected.");
                else if (mcma.UILayers.Length == 0) UI::Text("No menu UI layers.");
                else DrawManiaAppUILayers(mcma);
                UI::EndTabItem();
            }
            if (UI::BeginTabItem("Playground")) {
                if (cmap is null) UI::Text("CurrentManiaAppPlayground is null!\nTry loading a map.");
                else if (cmap.UILayers.Length == 0) UI::Text("Waiting for UILayers...");
                else DrawManiaAppUILayers(cmap);
                UI::EndTabItem();
            }
            if (UI::BeginTabItem("Editor")) {
                if (PluginMapType is null) UI::Text("PluginMapType is null!\nTry loading a map in the editor.");
                else if (PluginMapType.UILayers.Length == 0) UI::Text("Waiting for UILayers...");
                else DrawManiaAppUILayers(PluginMapType);
                UI::EndTabItem();
            }
            UI::EndTabBar();
        }
        UI::End();  // GOLF: moved outside block above, caused dangling ui
    }
#endif
}
void RenderMenu() {
    if (UI::BeginMenu(Icons::PhoneSquare + " MLHook")) {
        if (UI::MenuItem("Logs (from Injected ML)", "", g_LogsWindowOpen)) g_LogsWindowOpen = !g_LogsWindowOpen;
#if SIG_DEVELOPER
        RenderEventInspectorMenuItem();
        if (UI::MenuItem(Icons::Map + " UILayers Browser", "", g_windowVisible)) g_windowVisible = !g_windowVisible;
#endif
        UI::EndMenu();
    }
}
void RenderMenuMain() {
    if (!g_capturing) return;
    if (UI::BeginMenu("\\$f00" + Icons::Circle + "\\$z Event Capture: (" + lastEventCount + ")")) {
        RenderEventInspectorMenuItem();
        UI::Separator();
        for (uint i = 0; i < AllEventSources.Length; i++) UI::MenuItem(EventSourceToString(AllEventSources[i]), "\\$ddd" + (AllEventSources[i] == EventSource::Any ? totalEvents : uint(eventSources[tostring(AllEventSources[i])])), false, false);
        UI::Separator();
        if (UI::MenuItem("Stop Capture", "", false)) g_capturing = false;
        UI::EndMenu();
    } else {
        bool wasClicked = UI::IsItemClicked();
        UI::SetTooltip("This will slow down game-code.\nPlease don't forget to turn it off.");
        if (!wasClicked) lastEventCount = totalEvents;
    }
}
MwFastBuffer<wstring> ArrStringToFastBufferWString(const string[]&in ss) {
    MwFastBuffer<wstring> ret;
    for (uint i = 0; i < ss.Length; i++) ret.Add(wstring(ss[i]));
    return ret;
}
void CaptureEvent(const string&in type, MwFastBuffer<wstring>&in data, EventSource&in source, const string&in annotation = "", CGameUILayer@ layer = null, CGameEditorPluginHandle@ handle = null) {
    if (g_capturing) _RecordCaptured(CustomEvent(type, data, source, annotation, layer, handle));
}
void CaptureMLScriptEvent(CGameManialinkScriptEvent@ event) {
    if (g_capturing) _RecordCaptured(CustomEvent("CGameManialinkScriptEvent::EType::" + tostring(event.Type), ArrStringToFastBufferWString({ tostring(event.KeyCode), event.KeyName, event.CharPressed, event.ControlId, tostring(event.MenuNavAction), event.IsActionAutoRepeat ? "t" : "f", event.CustomEventType, FastBufferWStringToString(event.CustomEventData), event.PluginCustomEventType, FastBufferWStringToString(event.PluginCustomEventData) }), EventSource::ML_SE));
}
void CheckForPendingEvents() {
    if (noIntercept || !g_capturing) return;
    if (targetSH !is null && targetSH.PendingEvents.Length > 0) {
        if (targetSHChecker.ShouldCheckAgain(targetSH.PendingEvents.Length, tostring(targetSH.PendingEvents[targetSH.PendingEvents.Length - 1].Type))) for (uint i = 0; i < targetSH.PendingEvents.Length; i++) CaptureMLScriptEvent(targetSH.PendingEvents[i]);
    } else targetSHChecker.Reset();
    if (targetMenuSH !is null && targetMenuSH.PendingEvents.Length > 0) {
        if (targetMenuSHChecker.ShouldCheckAgain(targetMenuSH.PendingEvents.Length, tostring(targetMenuSH.PendingEvents[targetMenuSH.PendingEvents.Length - 1].Type))) for (uint i = 0; i < targetMenuSH.PendingEvents.Length; i++) CaptureMLScriptEvent(targetMenuSH.PendingEvents[i]);
    } else targetMenuSHChecker.Reset();
    if (targetEditorSH !is null && targetEditorSH.PendingEvents.Length > 0) {
        if (targetEditorSHChecker.ShouldCheckAgain(targetEditorSH.PendingEvents.Length, tostring(targetEditorSH.PendingEvents[targetEditorSH.PendingEvents.Length - 1].Type))) for (uint i = 0; i < targetEditorSH.PendingEvents.Length; i++) CaptureMLScriptEvent(targetEditorSH.PendingEvents[i]);
    } else targetEditorSHChecker.Reset();
    if (cmap !is null && cmap.PendingEvents.Length > 0) {
        if (g_capturing && cmapChecker.ShouldCheckAgain(cmap.PendingEvents.Length, tostring(cmap.PendingEvents[cmap.PendingEvents.Length - 1].Type))) {
            for (uint i = 0; i < cmap.PendingEvents.Length; i++) {
                string[] data;
                switch (cmap.PendingEvents[i].PlaygroundType) {
                    case CGameManiaAppPlaygroundScriptEvent::EType::LayerCustomEvent:
                    case CGameManiaAppPlaygroundScriptEvent::EType::KeyPress:
                    case CGameManiaAppPlaygroundScriptEvent::EType::_02:
                    case CGameManiaAppPlaygroundScriptEvent::EType::MenuNavigation:
                    case CGameManiaAppPlaygroundScriptEvent::EType::RecordUpdated:
                    case CGameManiaAppPlaygroundScriptEvent::EType::RecordsUpdated:
                        data = { "", "todo: CGameManiaAppPlaygroundScriptEvent::EType::" + tostring(cmap.PendingEvents[i].PlaygroundType) };
                        break;
                    case CGameManiaAppPlaygroundScriptEvent::EType::PlaygroundScriptEvent:
                        data = { cmap.PendingEvents[i].PlaygroundScriptEventType, FastBufferWStringToString(cmap.PendingEvents[i].PlaygroundScriptEventData) };
                        break;
                    case CGameManiaAppPlaygroundScriptEvent::EType::GhostAdded:
                        data = { (cmap.PendingEvents[i].Ghost is null) ? "Ghost(null)" : ("Ghost(id=" + cmap.PendingEvents[i].Ghost.Id.Value + ', Nickname="' + cmap.PendingEvents[i].Ghost.Nickname + '", ...(todo)...)') };
                        break;
                    case CGameManiaAppPlaygroundScriptEvent::EType::OnPlayerTriggerSpecial:
                        data = { "EGameplaySpecialType::" + tostring(cmap.PendingEvents[i].GameplaySpecialType), "EGameplayTurboRoulette::" + tostring(cmap.PendingEvents[i].GameplayTurboRoulette), tostring(cmap.PendingEvents[i].IsBoostUpElseDown) };
                        break;
                    case CGameManiaAppPlaygroundScriptEvent::EType::OnPlayerTriggerWaypoint:
                        data = { tostring(cmap.PendingEvents[i].IsFinish), tostring(cmap.PendingEvents[i].IsNewLap), tostring(cmap.PendingEvents[i].DiffWithBestRace_IsValid), tostring(cmap.PendingEvents[i].DiffWithBestLap_IsValid), tostring(cmap.PendingEvents[i].WaypointLandmarkIndex), tostring(cmap.PendingEvents[i].RaceWaypointTime), tostring(cmap.PendingEvents[i].LapWaypointTime), tostring(cmap.PendingEvents[i].DiffWithBestRace), tostring(cmap.PendingEvents[i].DiffWithBestLap), tostring(cmap.PendingEvents[i].RaceWaypointCount), tostring(cmap.PendingEvents[i].LapWaypointCount) };
                        break;
                }
                _RecordCaptured(CustomEvent("PlaygroundType::" + tostring(cmap.PendingEvents[i].PlaygroundType), ArrStringToFastBufferWString(data), EventSource::MAPG_SE, ""));
            }
        }
    } else cmapChecker.Reset();
    if (cmap !is null && cmap.Input !is null && cmap.Input.PendingEvents.Length > 0) {
        if (g_capturing && InputMgrChecker.ShouldCheckAgain(cmap.Input.PendingEvents.Length, tostring(cmap.Input.PendingEvents[cmap.Input.PendingEvents.Length - 1].Type))) for (uint i = 0; i < cmap.Input.PendingEvents.Length; i++) _RecordCaptured(CustomEvent("CInputScriptEvent::EType::" + tostring(cmap.Input.PendingEvents[i].Type), ArrStringToFastBufferWString({ "EButton::" + tostring(cmap.Input.PendingEvents[i].Button), tostring(cmap.Input.PendingEvents[i].KeyCode), cmap.Input.PendingEvents[i].KeyName, cmap.Input.PendingEvents[i].IsAutoRepeat ? "t" : "f" }), EventSource::InputSE, ""));
    } else InputMgrChecker.Reset();
    if (mcma !is null && mcma.PendingEvents.Length > 0) {
        if (g_capturing && mcmaChecker.ShouldCheckAgain(mcma.PendingEvents.Length, tostring(mcma.PendingEvents[mcma.PendingEvents.Length - 1].Type)))
            for (uint i = 0; i < mcma.PendingEvents.Length; i++) {
                string[] data;
                CGameUILayer@ layer;
                if (mcma.PendingEvents[i].Type == CGameManiaAppScriptEvent::EType::KeyPress) data = { tostring(mcma.PendingEvents[i].KeyCode), mcma.PendingEvents[i].KeyName, mcma.PendingEvents[i].IsActionAutoRepeat ? "t" : "f" };
                else if (mcma.PendingEvents[i].Type == CGameManiaAppScriptEvent::EType::MenuNavigation || uint(mcma.PendingEvents[i].Type) == 32759) data = { "EMenuNavAction::" + tostring(mcma.PendingEvents[i].MenuNavAction), mcma.PendingEvents[i].IsActionAutoRepeat ? "t" : "f" };
                else if (mcma.PendingEvents[i].Type == CGameManiaAppScriptEvent::EType::LayerCustomEvent) {
                    data = { mcma.PendingEvents[i].CustomEventType, FastBufferWStringToString(mcma.PendingEvents[i].CustomEventData) };
                    @layer = mcma.PendingEvents[i].CustomEventLayer;
                } else if (mcma.PendingEvents[i].Type == CGameManiaAppScriptEvent::EType::ExternalCustomEvent) data = { mcma.PendingEvents[i].ExternalEventType, FastBufferWStringToString(mcma.PendingEvents[i].ExternalEventData) };
                _RecordCaptured(CustomEvent("CGameManiaAppScriptEvent::EType::" + tostring(mcma.PendingEvents[i].Type), ArrStringToFastBufferWString(data), EventSource::MA_SE, "", layer));
            }
    } else mcmaChecker.Reset();
    if (PluginMapType !is null && PluginMapType.PendingEvents.Length > 0) {
        if (g_capturing && PluginMapTypeChecker.ShouldCheckAgain(PluginMapType.PendingEvents.Length, tostring(PluginMapType.PendingEvents[PluginMapType.PendingEvents.Length - 1].Type)))
            for (uint i = 0; i < PluginMapType.PendingEvents.Length; i++) {
                string[] data;
                CGameUILayer@ layer;
                if (PluginMapType.PendingEvents[i].Type == CGameEditorPluginMapScriptEvent::EType::KeyPress) data = { tostring(PluginMapType.PendingEvents[i].KeyCode), PluginMapType.PendingEvents[i].KeyName, PluginMapType.PendingEvents[i].IsActionAutoRepeat ? "t" : "f" };
                else if (PluginMapType.PendingEvents[i].Type == CGameEditorPluginMapScriptEvent::EType::MenuNavigation) data = { "EMenuNavAction::" + tostring(PluginMapType.PendingEvents[i].MenuNavAction), PluginMapType.PendingEvents[i].IsActionAutoRepeat ? "t" : "f" };
                else if (PluginMapType.PendingEvents[i].Type == CGameEditorPluginMapScriptEvent::EType::LayerCustomEvent) {
                    data = { PluginMapType.PendingEvents[i].CustomEventType, FastBufferWStringToString(PluginMapType.PendingEvents[i].CustomEventData) };
                    @layer = PluginMapType.PendingEvents[i].CustomEventLayer;
                } else if (PluginMapType.PendingEvents[i].Type == CGameEditorPluginMapScriptEvent::EType::EditAnchor) data = { PluginMapType.PendingEvents[i].EditedAnchorDataId.GetName() };
                else data = { "?? (see CaptureTypes.as)" };
                _RecordCaptured(CustomEvent("CGameEditorPluginMapScriptEvent::EType::" + tostring(PluginMapType.PendingEvents[i].Type), ArrStringToFastBufferWString(data), EventSource::PMT_SE, "", layer));
            }
    } else PluginMapTypeChecker.Reset();
}
void CheckProvidedManialinkPage(const string&in src) {
    if (src.Contains("<manialink")) throw("Refusing to inject ML script that already contains `<manialink>` tags. Please do not include these in your script (other ML tags are fine).");
}
void CleanUpLayer(CGameUILayer@ layer) {
    if (layer is null) return;
    layer.ManialinkPage = MinimalManialinkPageCode;
    layer.AttachId = "RemnantOfHook_RemoveMe";
}
void DrawManiaAppUILayers(CGameManiaApp@ mApp) {
    UI::Text("Create UI Layer:");
    draftMLPage = UI::InputTextMultiline("ManialinkPage", draftMLPage);
    if (UI::Button("UILayerCreate")) {
        auto layer = mApp.UILayerCreate();
        layer.AttachId = "MLHook Temp " + Time::Now;
        if (draftMLPage.Length > 0) layer.ManialinkPage = draftMLPage;
        draftMLPage = MinimalManialinkPageCode;
    }
    UI::SameLine();
    UI::Dummy(vec2(25.0f, 0.0f));
    UI::SameLine();
    if (UI::Button("Reset draft page code")) draftMLPage = MinimalManialinkPageCode;
    UI::Separator();
    if (UI::BeginChild("ui layers")) {
        if (UI::BeginTable("layers list table", 6, UI::TableFlags::SizingStretchProp)) {
            UI::TableSetupColumn("Ix / MwId", UI::TableColumnFlags::WidthFixed, 75.0);
            UI::TableSetupColumn("Visible", UI::TableColumnFlags::WidthFixed);
            UI::TableSetupColumn("##NodBtn", UI::TableColumnFlags::WidthFixed);
            UI::TableSetupColumn("##Running", UI::TableColumnFlags::WidthFixed);
            UI::TableSetupColumn("ML Page Name", UI::TableColumnFlags::WidthFixed);
            UI::TableSetupColumn("##OptsBtnsExtra", UI::TableColumnFlags::WidthStretch);
            UI::ListClipper clip(mApp.UILayers.Length);
            while (clip.Step()) {
                for (int i = clip.DisplayStart; i < clip.DisplayEnd; i++) {
                    auto @layer = mApp.UILayers[i];
                    UI::TableNextRow();
                    UI::TableNextColumn();
                    UI::AlignTextToFramePadding();
                    if (layer is null || layer.ManialinkPage.Length < 10) {
                        UI::Text("" + i + ". Skipped");
                        UI::TableNextColumn();
                        UI::TableNextColumn();
                        UI::TableNextColumn();
                        UI::TableNextColumn();
                        UI::Text("Empty page. Attach ID: " + layer.AttachId);
                        continue;
                    }
                    UI::PushID(layer);
                    UI::Text("" + i + (layer.IdName.Length == 0 ? "" : " \\$fd7" + layer.IdName));
                    UI::TableNextColumn();
                    layer.IsVisible = UI::Checkbox("", layer.IsVisible);
                    UI::SetTooltip("IsVisible");
                    UI::TableNextColumn();
                    if (UI::Button(Icons::Cube + " Nod")) ExploreNod(layer);
                    UI::TableNextColumn();
                    UI::Text(layer.IsLocalPageScriptRunning ? "\\$2f2" + Icons::PlayCircleO : "\\$f22" + Icons::StopCircleO);
                    UI::SetTooltip("layer.IsLocalPageScriptRunning");
                    auto pageStart = layer.ManialinkPageUtf8.SubStr(0, Math::Min(layer.ManialinkPage.Length, 127));
                    auto mlPage = pageStart.Length > 10 ? pageStart.Trim() : pageStart;
                    string pageName;
                    if (mlPage.StartsWith('<manialink name="')) {
                        auto chunks = mlPage.Split('"');
                        if (chunks.Length > 1) pageName = chunks[1];
                    } else if (layer.AttachId != "Unassigned") pageName = layer.AttachId;
                    UI::TableNextColumn();
                    if (pageName.Length > 0) UI::Text(pageName);
                    UI::TableNextColumn();
                    if (UI::Button("Copy ML")) {
                        IO::SetClipboard(cast<CGameUILayer>(layer).ManialinkPageUtf8);
                        UI::ShowNotification(Meta::ExecutingPlugin().Name, "Copied Manialink for " + pageName);
                    }
                    UI::PopID();
                }
            }
            UI::EndTable();
        }
    }
    UI::EndChild();
}
bool _EventMeetsFilterConditions(CustomEvent@ event) {
    return (f_type == "" || f_invType != event.s_type.Contains(f_type)) && (f_source == EventSource::Any || f_invSource == (event.source != f_source));
}
string EventSourceToString(EventSource es) {
    switch (es) {
        case EventSource::LayerCE:   return "\\$db2" + tostring(es) + "\\$z";
        case EventSource::PG_SendCE: return "\\$2d2" + tostring(es) + "\\$z";
        case EventSource::SH_SendCE: return "\\$d2d" + tostring(es) + "\\$z";
        case EventSource::PluginCE:  return "\\$b61" + tostring(es) + "\\$z";
        case EventSource::ML_SE:     return "\\$6bf" + tostring(es) + "\\$z";
        case EventSource::MA_SE:     return "\\$f22" + tostring(es) + "\\$z";
        case EventSource::MAPG_SE:   return "\\$f19" + tostring(es) + "\\$z";
        case EventSource::InputSE:   return "\\$19f" + tostring(es) + "\\$z";
        case EventSource::PMT_SE:    return "\\$1f9" + tostring(es) + "\\$z";
    }
    return tostring(es);
}
string FastBufferWStringToString(MwFastBuffer<wstring>&in fbws) {
    auto items = array<string>(fbws.Length);
    for (uint i = 0; i < fbws.Length; i++) items[i] = '"' + string(fbws[i]).Replace('"', '\\"') + '"';
    return "{" + Text::Join(items, ", ") + "}";
}
string GenManialinkPageForOutbound(OutboundMessage@[]@ outboundMsgs, const string&in declareQFor, const string&in declareNWQFor = "UI") {
    if (outboundMsgs.Length == 0) return "";
    dictionary msgsFor;
    string _outboundMsgs;
    for (uint i = 0; i < outboundMsgs.Length; i++) {
        if (!msgsFor.Exists(outboundMsgs[i].QueueTypeAndName)) @msgsFor[outboundMsgs[i].QueueTypeAndName] = StringAccumulator(outboundMsgs[i].queueName, outboundMsgs[i].IsNetwrite ? declareNWQFor : declareQFor, outboundMsgs[i].IsNetwrite);
        cast<StringAccumulator>(msgsFor[outboundMsgs[i].QueueTypeAndName]).Add("[" + Text::Join(outboundMsgs[i].msgs, ",") + "]");
    }
    trace("MLHook preparing " + outboundMsgs.Length + " outbound messages to ML");
    outboundMsgs = {};
    auto keys = msgsFor.GetKeys();
    for (uint i = 0; i < keys.Length; i++) {
        auto sa = cast<StringAccumulator>(msgsFor[keys[i]]);
        _outboundMsgs += "  declare " + keys[i] + " for " + sa.qFor + ";\n";
        if (sa.isNetwrite) _outboundMsgs += "  declare netwrite Integer " + sa.name + "_Last for " + sa.qFor + "; " + sa.name + "_Last += 1;\n";
        for (uint j = 0; j < sa.items.Length; j++) _outboundMsgs += "  " + sa.name + ".add(" + sa.items[j] + ");\n";
    }
    return '\n<manialink name="MLHook_DataInjection" version="3"><script><!-- \nmain() {\ndeclare Integer _Nonce = ' + Time::Now + ";\nyield;\n" + _outboundMsgs + '\nSendCustomEvent("MLHook_Debug_RanMsgSend", [""^_Nonce]);\n}\n--></script>\n</manialink>';
}
MLHook::HookMLEventsByType@[]@ GetHooksByPlugin(const string&in pluginID) {
    auto hooks = cast<MLHook::HookMLEventsByType@[]>(hooksByPlugin[pluginID]);
    if (hooks is null) {
        @hooks = {};
        @hooksByPlugin[pluginID] = hooks;
    }
    return hooks;
}
MLHook::HookMLEventsByType@[]@ GetHooksByType(const string&in type, bool createIfAbsent = true) {
    auto hooks = cast<MLHook::HookMLEventsByType@[]>(hooksByType[type]);
    if (hooks is null && createIfAbsent) {
        @hooks = {};
        @hooksByType[type] = hooks;
    }
    return hooks;
}
void InjectIfNotPresent(CGameManiaApp@ mApp, InjectionSpec@ spec) {
    bool alreadyExists = false;
    CGameUILayer@ layer;
    for (uint i = 0; i < mApp.UILayers.Length; i++) {
        @layer = mApp.UILayers[i];
        if (layer.AttachId == MLHook::GlobalPrefix + spec.PageUID) {
            alreadyExists = true;
            break;
        }
    }
    if (alreadyExists) {
        if (spec.replace) {
            if (layer.AttachId != MLHook::GlobalPrefix + spec.PageUID) throw("Unexpected AttachId mismatch");
            layer.ManialinkPage = spec.ManialinkPage;
            @spec.Layer = layer;
        }
        return;
    }
    @layer = mApp.UILayerCreate();
    layer.AttachId = MLHook::GlobalPrefix + spec.PageUID;
    layer.ManialinkPage = spec.ManialinkPage;
    @spec.Layer = layer;
}
void MainCoro() {
    while (true) {
        yield(2);
        RunPendingInjections();
        RunPendingMenuInjections();
        RunPendingEditorInjections();
        if (cmap !is null && outboundMLMessages.Length > 0) {
            while (cmap is null || !uiPopulated || !manialinkHooksSetUp) yield();
            if (targetSH is null) throw("targetSH is null; should never happen?");
            RunPendingInjections();
            UpdateLayerWAttachIdOrMake(cmap, MLHook_DataInjectionAttachId, GenManialinkPageForOutbound(outboundMLMessages, "ClientUI"));
        }
        if (mcma !is null && outboundMenuMLMessages.Length > 0) {
            while (mcma is null || mcma.UILayers.Length < 20 || !manialinkMenuHooksSetUp) yield();
            if (targetMenuSH is null) throw("targetMenuSH is null; should never happen?");
            RunPendingMenuInjections();
            UpdateLayerWAttachIdOrMake(mcma, MLHook_DataInjectionAttachId, GenManialinkPageForOutbound(outboundMenuMLMessages, "LocalUser"));
        }
        if (PluginMapType !is null && outboundEditorMLMessages.Length > 0) {
            while (cast<CGameCtnEditorFree>(GetApp().Editor) is null || !manialinkEditorHooksSetUp) yield();
            if (targetEditorSH is null) throw("targetEditorSH is null; should never happen?");
            RunPendingEditorInjections();
            UpdateLayerWAttachIdOrMake(PluginMapType, MLHook_DataInjectionAttachId, GenManialinkPageForOutbound(outboundEditorMLMessages, "LocalUser"));
        }
    }
}
void MaybeDrawNodExplorerBtnFor(const string&in label, CMwNod@ nod) {
    UI::SameLine();
    if (nod !is null && UI::Button(Icons::Cube + " " + label + " Nod")) ExploreNod(nod);
}
void ml_log(const string&in msg) {
    logMsgsFromML.InsertLast((Time::FormatString("\\$888(%H:%M:%S)\\$z ", Time::Stamp) + msg).Replace("\n", "\\n"));
    if (S_PassThroughMLLogs) trace(msg);
}
void NotifyError(const string&in msg) {
    warn(msg);
    UI::ShowNotification("MLHook Error", msg, vec4(0.9f, 0.6f, 0.1f, 0.5f), 7500);
}
void NotifyVersionIssue(const string&in msg) {
    warn(msg);
    UI::ShowNotification("MLHook Version Issue", msg, vec4(0.9f, 0.6f, 0.3f, 0.5f), 20000);
}
void OnEvent(MLHook::PendingEvent@ event) {
    if (hooksByType.Exists(event.type)) pendingEvents.InsertLast(event);
}
void Panic(const string&in msg) {
    panic = true;
    warn("[PANIC MODE] Activation reason: " + msg);
    UI::ShowNotification("\\$sMLHook Panic Mode", "\\$sMLHook encountered a serious error and is terminating for your safety.\n> " + msg, vec4(0.7f, 0.3f, 0.2f, 0.85f), 10000);
}
void _ProcessAllEventsFor(CustomEvent@[]@ eventQueue, SendEventF@ funcSendEvent) {
    noIntercept = true;
    for (uint i = 0; i < eventQueue.Length; i++) funcSendEvent(eventQueue[i]);
    noIntercept = false;
    eventQueue = {};
}
void _RecordCaptured(CustomEvent@ event) {
    totalEvents++;
    eventSources[tostring(event.source)] = uint(eventSources[tostring(event.source)]) + 1;
    eventTypes[event.type] = uint(eventTypes[event.type]) + 1;
    if (recentEventHashLookup.Exists(event.ToString())) {
        auto priorEvent = cast<CustomEvent>(recentEventHashLookup[event.ToString()]);
        if (priorEvent.time == uint(Time::Stamp)) {
            priorEvent.repeatCount++;
            return;
        }
    }
    @recentEventHashLookup[event.ToString()] = event;
    events.InsertLast(event);
    if (_EventMeetsFilterConditions(event)) f_events.InsertLast(event);
}
void RemoveInjected(CGameManiaApp@ mApp, InjectionSpec@[]@ currentInjections, const string&in PageUID) {
    for (uint i = 0; i < currentInjections.Length; i++)
        if (currentInjections[i].PageUID == PageUID) {
            currentInjections.RemoveAt(i);
            break;
        }
    if (mApp is null) return;
    for (uint i = 0; i < mApp.UILayers.Length; i++)
        if (mApp.UILayers[i].AttachId == MLHook::GlobalPrefix + PageUID) {
            CleanUpLayer(mApp.UILayers[i]);
            break;
        }
}
void RenderEventInspectorMenuItem() {
    if (UI::MenuItem("\\$2f8" + Icons::ListAlt + "\\$z ML Event Inspector", "", g_eventWindowVisible)) g_eventWindowVisible = !g_eventWindowVisible;
}
void RunGhostTest() {
    if (targetSH is null) {
        UI::ShowNotification("toggle ghost", "targetSH is null == true");
        return;
    }
    SH_SCE_EventQueue.InsertLast(CustomEvent("TMxSM_Race_Record_ToggleGhost", { "da4642f9-6acf-43fe-88b6-b120ff1308ba" }));
    SH_SCE_EventQueue.InsertLast(CustomEvent("TMxSM_Race_Record_ToggleGhost", { "8d90f6c6-5a03-4fd3-8026-791c4d7404db" }));
    SH_SCE_EventQueue.InsertLast(CustomEvent("TMxSM_Race_Record_ToggleGhost", { "41122fb7-f264-448e-9660-a418f438e58b" }));
    SH_SCE_EventQueue.InsertLast(CustomEvent("TMxSM_Race_Record_ToggleGhost", { "1336b019-0d7d-43f7-b227-ff336f8b7140" }));
    SH_SCE_EventQueue.InsertLast(CustomEvent("TMxSM_Race_Record_ToggleGhost", { "2a13aa7d-992d-4a7c-a3c5-d29b08b7f8cb" }));
    SH_SCE_EventQueue.InsertLast(CustomEvent("TMxSM_Race_Record_ToggleGhost", { "7ccc9d81-bc43-4faa-b454-46bed6b6d4f5" }));
    SH_SCE_EventQueue.InsertLast(CustomEvent("TMxSM_Race_Record_ToggleGhost", { "aca96daf-0fda-4496-9887-22e616d8a481" }));
}
void RunPendingEditorInjections() {
    if (PluginMapType is null) return;
    for (uint i = 0; i < Editor_InjectQueue.Length; i++) {
        InjectIfNotPresent(PluginMapType, Editor_InjectQueue[i]);
        Editor_CurrentInjections.InsertLast(Editor_InjectQueue[i]);
    }
    Editor_InjectQueue = {};
}
void RunPendingInjections() {
    if (cmap is null || cmap.UILayers.Length < 10) return;
    for (uint i = 0; i < CMAP_InjectQueue.Length; i++) {
        InjectIfNotPresent(cmap, CMAP_InjectQueue[i]);
        CMAP_CurrentInjections.InsertLast(CMAP_InjectQueue[i]);
    }
    CMAP_InjectQueue = {};
}
void RunPendingMenuInjections() {
    if (mcma is null || mcma.UILayers.Length < 20) return;
    for (uint i = 0; i < Menu_InjectQueue.Length; i++) {
        InjectIfNotPresent(mcma, Menu_InjectQueue[i]);
        Menu_CurrentInjections.InsertLast(Menu_InjectQueue[i]);
    }
    Menu_InjectQueue = {};
}
void SendEditorEvents_RunOnlyWhenSafe() {
    if (panic) return;
    try {
        if (PluginMapType is null || targetEditorSH is null || targetEditorSH.Page is null) return;
        if (lastEditorTime != targetEditorSH.Now) {
            lastEditorTime = targetEditorSH.Now;
            _ProcessAllEventsFor(Editor_SH_SCE_EventQueue, function(CustomEvent@ event) {
                targetEditorSH.SendCustomEvent(event.type, event.data);
            });
        }
    } catch {
        Panic("Exception in SendEditorEvents_RunOnlyWhenSafe: " + getExceptionInfo());
    }
}
void SendEvents_RunOnlyWhenSafe() {
    if (panic) return;
    try {
        if (cmap is null || targetSH is null || targetSH.Page is null) return;
        if (lastGameTime != targetSH.GameTime) {
            lastGameTime = targetSH.GameTime;
            _ProcessAllEventsFor(SH_SCE_EventQueue, function(CustomEvent@ event) {
                targetSH.SendCustomEvent(event.type, event.data);
            });
            _ProcessAllEventsFor(PG_SCE_EventQueue, function(CustomEvent@ event) {
                cmap.SendCustomEvent(event.type, event.data);
            });
        }
    } catch {
        Panic("Exception in SendEvents_RunOnlyWhenSafe: " + getExceptionInfo());
    }
}
void SendMenuEvents_RunOnlyWhenSafe() {
    if (panic) return;
    try {
        if (mcma is null || targetMenuSH is null || targetMenuSH.Page is null) return;
        if (lastMenuTime != targetMenuSH.Now) {
            lastMenuTime = targetMenuSH.Now;
            _ProcessAllEventsFor(Menu_SH_SCE_EventQueue, function(CustomEvent@ event) {
                targetMenuSH.SendCustomEvent(event.type, event.data);
            });
        }
    } catch {
        Panic("Exception in SendMenuEvents_RunOnlyWhenSafe: " + getExceptionInfo());
    }
}
void SetUpMenu() {
    while (mcma is null || mcma.UILayers.Length < 20) yield();
    sleep(50);
    while (!manialinkMenuHooksSetUp) {
        yield();
        if (mcma !is null && !manialinkMenuHooksSetUp) {
            auto layer = mcma.UILayerCreate();
            layer.AttachId = ML_Setup_AttachId;
            layer.ManialinkPage = '<manialink name="MLHook_AngelScript_CallBack" version="3">\n<script><!--\nmain() {\n\twhile(True) {\n\t\tSendCustomEvent("' + _MenuHookEventName + '", []);\n\t\tyield;\n\t}\n}\n--></script>\n</manialink>';
            @targetMenuSH = cast<CGameManiaAppTitleLayerScriptHandler>(layer.LocalPage.ScriptHandler);
        }
    }
    if (targetMenuSH is null) {
        NotifyError("Failed to set up main menu ML hook.");
        return;
    }
    while (mcma is null || mcma.UILayers.Length < 20) yield();
    for (uint i = 0; i < Menu_CurrentInjections.Length; i++) InjectIfNotPresent(mcma, Menu_CurrentInjections[i]);
}
void UnregisterMLHook(MLHook::HookMLEventsByType@ hookObj) {
    if (hookObj is null) return;
    auto types = hooksByType.GetKeys();
    string[] remTypes;
    uint removed = 0;
    for (uint i = 0; i < types.Length; i++) {
        auto hooks = GetHooksByType(types[i], false);
        if (hooks is null) continue;
        int hookIx = hooks.FindByRef(hookObj);
        while (hookIx >= 0) {
            hooks.RemoveAt(hookIx);
            remTypes.InsertLast(types[i]);
            hookIx = hooks.FindByRef(hookObj);
            removed++;
        }
        if (hooks.Length == 0) hooksByType.Delete(types[i]);
    }
    if (remTypes.Length > 0) trace("UnregisteredMLHook objects (" + removed + ") for types: " + Text::Join(remTypes, ", "));
}
void UpdateFilter() {
    CustomEvent@[] tmp;
    for (uint i = 0; i < events.Length; i++) if (_EventMeetsFilterConditions(events[i])) tmp.InsertLast(events[i]);
    f_events = tmp;
}
CGameUILayer@ UpdateLayerWAttachIdOrMake(CGameManiaApp@ mApp, const string&in AttachId, wstring&in ManialinkPage) {
    if (mApp is null || mApp.UILayers.Length == 0) return null;
    CGameUILayer@ layer;
    bool foundLayer = false;
    for (uint i = mApp.UILayers.Length; i --> 0;) {
        @layer = mApp.UILayers[i];
        foundLayer = layer.AttachId == AttachId;
        if (foundLayer && layer.IsLocalPageScriptRunning) continue;
        if (foundLayer) break;
    }
    if (!foundLayer) {
        @layer = mApp.UILayerCreate();
        layer.AttachId = AttachId;
    }
    layer.ManialinkPage = ManialinkPage;
    return layer;
}
void WatchForEditor() {
    while (true) {
        yield();
        while (PluginMapType is null) yield();
        while (!manialinkEditorHooksSetUp) {
            if (PluginMapType !is null && !manialinkEditorHooksSetUp) {
                auto layer = PluginMapType.UILayerCreate();
                layer.AttachId = ML_Setup_AttachId;
                layer.ManialinkPage = '<manialink name="MLHook_AngelScript_CallBack" version="3">\n<script><!--\nmain() {\n\twhile(True) {\n\t\tSendCustomEvent("' + _EditorHookEventName + '", []);\n\t\tyield;\n\t}\n}\n--></script>\n</manialink>';
                @targetEditorSH = cast<CGameEditorPluginMapLayerScriptHandler>(layer.LocalPage.ScriptHandler);
            }
            yield();
        }
        if (targetEditorSH is null) continue;
        while (PluginMapType is null) yield();
        for (uint i = 0; i < Editor_CurrentInjections.Length; i++) InjectIfNotPresent(PluginMapType, Editor_CurrentInjections[i]);
        while (GetApp().Editor !is null || GetApp().LoadProgress.State == NGameLoadProgress::EState::Displayed) yield();
        @targetEditorSH = null;
    }
}
void WatchForSetup() {
    while (true) {
        @targetSH = null;
        while (GetApp().LoadProgress.State == NGameLoadProgress::EState::Displayed || cmap is null || !uiPopulated) yield();
        yield(10);
        while (cmap !is null && !manialinkHooksSetUp) {
            yield();
            if (cmap !is null && !manialinkHooksSetUp) {
                auto layer = cmap.UILayerCreate();
                layer.AttachId = ML_Setup_AttachId;
                layer.ManialinkPage = '<manialink name="MLHook_AngelScript_CallBack" version="3">\n<script><!--\nmain() {\n\twhile(True) {\n\t\tSendCustomEvent("' + _PlaygroundHookEventName + '", []);\n\t\tyield;\n\t}\n}\n--></script>\n</manialink>';
                @targetSH = cast<CSmArenaInterfaceManialinkScripHandler>(layer.LocalPage.ScriptHandler);
            }
        }
        if (targetSH is null) continue;
        while (!uiPopulated) yield();
        for (uint i = 0; i < CMAP_CurrentInjections.Length; i++) InjectIfNotPresent(cmap, CMAP_CurrentInjections[i]);
        yield();
        while (cmap !is null && GetApp().LoadProgress.State != NGameLoadProgress::EState::Displayed) {
            yield();
            if (!manialinkHooksSetUp || targetSH is null) break;
        }
    }
}
bool _CheckForEvents(CMwStack&in stack) {
    if (panic) return true;
    try {
        CheckForPendingEvents();
    } catch {
        Panic("Exception in _CheckForEvents: " + getExceptionInfo());
    }
    return true;
}
bool _LayerCustomEvent(CMwStack&in stack, CMwNod@ nod) {
    if (panic) return true;
    try {
        if (g_capturing || shouldRouteLayerEvents) {
            auto type = stack.CurrentWString(1);
            auto data = stack.CurrentBufferWString();
            if (g_capturing) CaptureEvent(type, data, EventSource::LayerCE, noIntercept ? "AS" : "", cast<CGameUILayer>(stack.CurrentNod(2)));
            if (shouldRouteLayerEvents && !type.EndsWith("_PreloadImages")) OnEvent(MLHook::PendingEvent(type, data));
        }
    } catch {
        Panic("Exception in _LayerCustomEvent: " + getExceptionInfo());
    }
    return true;
}
bool _SendCustomEvent(CMwStack&in stack, CMwNod@ nod) {
    if (panic) return true;
    try {
        CheckForPendingEvents();
        if (g_capturing || shouldRoutePlaygroundEvents) {
            auto type = stack.CurrentWString(1);
            auto data = stack.CurrentBufferWString();
            if (g_capturing) CaptureEvent(type, data, EventSource::PG_SendCE, noIntercept ? "AS" : "");
            if (shouldRoutePlaygroundEvents) OnEvent(MLHook::PendingEvent(type, data));
        }
    } catch {
        Panic("Exception in _SendCustomEvent: " + getExceptionInfo());
    }
    return true;
}
bool _SendCustomEventSH(CMwStack&in stack, CMwNod@ nod) {
    if (panic) return true;
    try {
        CheckForPendingEvents();
        auto s_type = string(stack.CurrentWString(1));
        bool is_mlhook_event = s_type.StartsWith(MLHook::GlobalPrefix);
        if (g_capturing) CaptureEvent(s_type, stack.CurrentBufferWString(), EventSource::SH_SendCE, noIntercept ? "AS" : "");
        if (noIntercept || !(is_mlhook_event || shouldRoutePlaygroundEvents)) return true;
        auto data = stack.CurrentBufferWString();
        OnEvent(MLHook::PendingEvent(s_type, data));
        if (!is_mlhook_event) return true;
        bool isPgTrigger = s_type == _PlaygroundHookEventName;
        bool isMenuTrigger = !isPgTrigger && s_type == _MenuHookEventName;
        bool isEditorTrigger = !isPgTrigger && !isMenuTrigger && s_type == _EditorHookEventName;
        if (isPgTrigger && targetSH !is null && targetSH.Page !is null) SendEvents_RunOnlyWhenSafe();
        else if (isMenuTrigger && targetMenuSH !is null && targetMenuSH.Page !is null) SendMenuEvents_RunOnlyWhenSafe();
        else if (isEditorTrigger && targetEditorSH !is null && targetEditorSH.Page !is null) SendEditorEvents_RunOnlyWhenSafe();
        if (s_type.StartsWith(MLHook::LogMePrefix)) ml_log("[" + s_type.SubStr(MLHook::LogMePrefix.Length) + " via MLHook] " + FastBufferWStringToString(data));
        if (isPgTrigger || isMenuTrigger || isEditorTrigger) _ML_Hook_Feed.OnEvent(MLHook::PendingEvent(s_type, data));
        return false;
    } catch {
        Panic("Exception in _SendCustomEventSH: " + getExceptionInfo());
        return true;
    }
}
bool _SendPluginEvent(CMwStack&in stack, CMwNod@ nod) {
    if (panic) return true;
    try {
        CheckForPendingEvents();
        if (g_capturing) CaptureEvent(stack.CurrentWString(1), stack.CurrentBufferWString(), EventSource::PluginCE, noIntercept ? "AS" : "", null, cast<CGameEditorPluginHandle>(stack.CurrentNod(2)));
    } catch {
        Panic("Exception in _SendPluginEvent: " + getExceptionInfo());
    }
    return true;
}
namespace MLHook {
    string get_DebugPrefix()             { return "MLHook_Debug_"; }
    string get_EditorHookEventName()     { return _EditorHookEventName; }
    string get_EventPrefix()             { return "MLHook_Event_"; }
    string get_GlobalPrefix()            { return "MLHook_"; }
    string get_LogMePrefix()             { return "MLHook_LogMe_"; }
    string get_MenuHookEventName()       { return _MenuHookEventName; }
    string get_NetQueuePrefix()          { return "MLHook_NetQueue_"; }
    // note: hardcoded in PlaygroundMLExecutionPointFeed
    string get_PlaygroundHookEventName() { return _PlaygroundHookEventName; }
    string get_QueuePrefix()             { return "MLHook_Inbound_"; }
    string get_Version()                 { return Meta::GetPluginFromID("MLHook").Version; }
    // Inject a ML page to editor.PluginMapType. The page name will be MLHook_PageUID.
    void InjectManialinkToEditor(const string&in PageUID, const string&in ManialinkPage, bool replace = false) {
        CheckProvidedManialinkPage(ManialinkPage);
        Editor_InjectQueue.InsertLast(InjectionSpec(PageUID, ToMLScript(ManialinkPage), Meta::ExecutingPlugin().ID, replace));
    }
    // Inject a ML page to the menu. The page name will be MLHook_PageUID.
    void InjectManialinkToMenu(const string&in PageUID, const string&in ManialinkPage, bool replace = false) {
        CheckProvidedManialinkPage(ManialinkPage);
        Menu_InjectQueue.InsertLast(InjectionSpec(PageUID, ToMLScript(ManialinkPage), Meta::ExecutingPlugin().ID, replace));
    }
    // Inject a ML page to the playground. The page name will be MLHook_PageUID.
    void InjectManialinkToPlayground(const string&in PageUID, const string&in ManialinkPage, bool replace = false) {
        CheckProvidedManialinkPage(ManialinkPage);
        CMAP_InjectQueue.InsertLast(InjectionSpec(PageUID, ToMLScript(ManialinkPage), Meta::ExecutingPlugin().ID, replace));
    }
    // Queue an event to send via Editor.PluginMapType's SendCustomEvent
    void Queue_Editor_SendCustomEvent(const string&in type, string[]&in data = {}) {
        Editor_SH_SCE_EventQueue.InsertLast(CustomEvent(type, data));
    }
    // Queue an event to send via a Menu ScriptHandler's SendCustomEvent
    void Queue_Menu_SendCustomEvent(const string&in type, string[]&in data = {}) {
        Menu_SH_SCE_EventQueue.InsertLast(CustomEvent(type, data));
    }
    // queue a message to a page in editor.PluginMapType with the given PageUID
    void Queue_MessageManialinkEditor(const string&in PageUID, const string&in msg) {
        outboundEditorMLMessages.InsertLast(OutboundMessage(PageUID, { msg }));
    }
    // queue messages to a page in editor.PluginMapType with the given PageUID
    void Queue_MessageManialinkEditor(const string&in PageUID, string[]&in msgs) {
        outboundEditorMLMessages.InsertLast(OutboundMessage(PageUID, msgs));
    }
    // queue a message to a page in the menu with the given PageUID
    void Queue_MessageManialinkMenu(const string&in PageUID, const string&in msg) {
        outboundMenuMLMessages.InsertLast(OutboundMessage(PageUID, { msg }));
    }
    // queue messages to a page in the menu with the given PageUID
    void Queue_MessageManialinkMenu(const string&in PageUID, string[]&in msgs) {
        outboundMenuMLMessages.InsertLast(OutboundMessage(PageUID, msgs));
    }
    // queue a message to a page with the given PageUID
    void Queue_MessageManialinkPlayground(const string&in PageUID, const string&in msg) {
        outboundMLMessages.InsertLast(OutboundMessage(PageUID, { msg }));
    }
    // queue messages to a page with the given PageUID
    void Queue_MessageManialinkPlayground(const string&in PageUID, string[]&in msgs) {
        outboundMLMessages.InsertLast(OutboundMessage(PageUID, msgs));
    }
    // queue a message to an ML page on the game server (via netwrite) with the given PageUID
    void Queue_MessageManialinkPlaygroundServer(const string&in PageUID, const string&in msg) {
        outboundMLMessages.InsertLast(OutboundMessage(PageUID, { msg }, true));
    }
    // queue messages to an ML page on the game server (via netwrite) with the given PageUID
    void Queue_MessageManialinkPlaygroundServer(const string&in PageUID, string[]&in msgs) {
        outboundMLMessages.InsertLast(OutboundMessage(PageUID, msgs, true));
    }
    // Queue an event to send via the Playground's SendCustomEvent
    void Queue_PG_SendCustomEvent(const string&in type, string[]&in data = {}) {
        PG_SCE_EventQueue.InsertLast(CustomEvent(type, data));
    }
    // *Deprecated* Queue an event to send via the Playground's SendCustomEvent
    void Queue_SendCustomEvent(const string&in type, string[]&in data = {}) {
        warn("deprecated, use Queue_PG_SendCustomEvent");
        Queue_PG_SendCustomEvent(type, data);
    }
    // Queue an event to send via a Playground ScriptHandler's SendCustomEvent
    void Queue_SH_SendCustomEvent(const string&in type, string[]&in data = {}) {
        SH_SCE_EventQueue.InsertLast(CustomEvent(type, data));
    }
    // deprecated in favor of Queue_MessageManialinkPlayground
    void Queue_ToInjectedManialink(const string&in PageUID, const string&in msg) {
        warn("deprecated; use Queue_MessageManialinkPlayground");
        Queue_MessageManialinkPlayground(PageUID, msg);
    }
    // Register a hook object to recieve events of the specified type (or the default for that page). The MLHook_Event_ prefix is automatically applied, except if isNadeoEvent is true
    void RegisterMLHook(HookMLEventsByType@ hookObj, const string&in _type = "", bool isNadeoEvent = false) {
        if (hookObj is null) {
            warn("RegisterMLHook was passed a null hook object!");
            return;
        }
        auto type = _type.Length == 0 ? hookObj.type : _type;
        if (!isNadeoEvent) {
            if (type.StartsWith(MLHook::EventPrefix)) warn("RegisterMLHook given a type that starts with the event prefix (this is probably wrong)");
            type = MLHook::EventPrefix + type;
        } else shouldRouteLayerEvents = shouldRoutePlaygroundEvents = true;
        auto hooks = GetHooksByType(type);
        if (hooks.FindByRef(hookObj) < 0) {
            hooks.InsertLast(hookObj);
            trace("registered MLHook event for type: " + type);
            auto hooks_ = GetHooksByPlugin(Meta::ExecutingPlugin().ID);
            if (hooks_.FindByRef(hookObj) < 0) hooks_.InsertLast(hookObj);
        } else warn("Attempted to add hook object for type " + type + " more than once. Refusing.");
    }
    /*
    *Warning:* Experimental.
    Register a function to be called during ML execution each frame. Note that the argument to the callback will always be null.
    Note that no way to remove these functions exists yet.
    */
    void RegisterPlaygroundMLExecutionPointCallback(MLFeedFunction@ func) {
        _ML_Hook_Feed.RegisterCallback(func);
    }
    // uninject all your plugins ML pages
    void RemoveAllInjectedML() {
        auto plugin = Meta::ExecutingPlugin();
        string[] toRem;
        for (uint i = 0; i < CMAP_CurrentInjections.Length; i++) if (CMAP_CurrentInjections[i].ExecPluginID == plugin.ID) toRem.InsertLast(CMAP_CurrentInjections[i].PageUID);
        for (uint i = CMAP_InjectQueue.Length; i --> 0;) if (CMAP_InjectQueue[i].ExecPluginID == plugin.ID) CMAP_InjectQueue.RemoveAt(i);
        for (uint i = 0; i < toRem.Length; i++) RemoveInjected(cmap, CMAP_CurrentInjections, toRem[i]);
        toRem = {};
        for (uint i = 0; i < Menu_CurrentInjections.Length; i++) if (Menu_CurrentInjections[i].ExecPluginID == plugin.ID) toRem.InsertLast(Menu_CurrentInjections[i].PageUID);
        for (uint i = Menu_InjectQueue.Length; i --> 0;) if (Menu_InjectQueue[i].ExecPluginID == plugin.ID) Menu_InjectQueue.RemoveAt(i);
        for (uint i = 0; i < toRem.Length; i++) RemoveInjected(mcma, Menu_CurrentInjections, toRem[i]);
        toRem = {};
        for (uint i = 0; i < Editor_CurrentInjections.Length; i++) if (Editor_CurrentInjections[i].ExecPluginID == plugin.ID) toRem.InsertLast(Editor_CurrentInjections[i].PageUID);
        for (uint i = Editor_InjectQueue.Length; i --> 0;) if (Editor_InjectQueue[i].ExecPluginID == plugin.ID) Editor_InjectQueue.RemoveAt(i);
        for (uint i = 0; i < toRem.Length; i++) RemoveInjected(PluginMapType, Editor_CurrentInjections, toRem[i]);
    }
    // Remove an injected ML page with the given PageUID from editor.PluginMapType
    void RemoveInjectedMLFromEditor(const string&in PageUID) {
        RemoveInjected(PluginMapType, Editor_CurrentInjections, PageUID);
    }
    // Remove an injected ML page with the given PageUID from the menu
    void RemoveInjectedMLFromMenu(const string&in PageUID) {
        RemoveInjected(mcma, Menu_CurrentInjections, PageUID);
    }
    // Remove an injected ML page with the given PageUID from the playground
    void RemoveInjectedMLFromPlayground(const string&in PageUID) {
        RemoveInjected(cmap, CMAP_CurrentInjections, PageUID);
    }
    // Deprecated. The intent was to ensure MLHook's api was compatible, but breaking changes are not expected any longer
    void RequireVersionApi(const string&in versionReq) {
        if (Version != versionReq && versionsAlsoCompatible.Find(versionReq) < 0) {
            auto caller = Meta::ExecutingPlugin();
            NotifyVersionIssue("caller: " + caller.Name + " requires MLHook version: " + versionReq + ", but MLHook is at version " + Version + " which is incompatible.");
            while (true) yield();
        }
    }
    // Convert Maniascript code to an ML page
    string ToMLScript(const string&in src) {
        return src.Trim().StartsWith("<") ? src : "\n<script><!--\n\n" + src + "\n\n--></script>\n";
    }
    // Unregister a hook object
    void UnregisterMLHookFromAll(HookMLEventsByType@ hookObj) {
        UnregisterMLHook(hookObj);
    }
    /*
    Unregister all of your plugins hooks and uninject ML pages (call in `OnDisabled` and `OnDestroyed`)
    This is the preferred way to unregister injections and hooks -- auto-detects the calling plugin.
    */
    void UnregisterMLHooksAndRemoveInjectedML() {
        RemoveAllInjectedML();
        auto plugin = Meta::ExecutingPlugin();
        if (hooksByPlugin.Exists(plugin.ID)) {
            auto hooks = GetHooksByPlugin(plugin.ID);
            for (uint i = 0; i < hooks.Length; i++) {
                UnregisterMLHook(hooks[i]);
                @hooks[i] = null;
            }
            hooks = {};
            hooksByPlugin.Delete(plugin.ID);
        }
        _ML_Hook_Feed.DeregisterCallbacksFrom(plugin);
    }
}
