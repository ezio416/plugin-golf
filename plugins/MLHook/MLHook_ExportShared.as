namespace MLHook {
    shared funcdef void MLFeedFunction(ref@ processedData);
    shared funcdef void MLFeedFunctionRaw(MwFastBuffer<wstring>&in data);
    shared class DebugLogAllHook : HookMLEventsByType {
        DebugLogAllHook(const string&in eventType) {
            super(eventType);
        }
        void OnEvent(PendingEvent@ event) override final {
            auto dataStr = event.data.Length == 0 ? "{" : "{ ";
            for (uint i = 0; i < event.data.Length; i++) {
                if (i > 0) dataStr += ", ";
                dataStr += event.data[i];
            }
            trace("[DebugLogAllHook] Type: " + type + ", Data: " + dataStr + (event.data.Length == 0 ? "" : " ") + "}");
        }
    }
    shared class HookMLEventsByType {
        private Meta::Plugin@ _sourcePlugin;
        private string        _type;
        Meta::Plugin@ get_SourcePlugin() final {
            if (_sourcePlugin is null) throw("SourcePlugin cannot be null! Make sure you call `super()` during your constructor.");
            return _sourcePlugin;
        }
        const string get_type() {
            return this._type;
        }
        HookMLEventsByType(const string&in typeToHook) {
            @_sourcePlugin = Meta::ExecutingPlugin();
            this._type = typeToHook;
        }
        void NotifyMLHookError(const string&in msg) final {
            warn(msg);
            UI::ShowNotification("MLHook Error", msg, vec4(0.9f, 0.6f, 0.1f, 0.5f), 7500);
        }
        void OnEvent(PendingEvent@ event) {
            throw("OnEvent unimplemented");
        }
    }
    shared class MLFeed : HookMLEventsByType {
        string[]          callbackPlugins;
        MLFeedFunction@[] callbacks;
        MLFeed(const string&in typeToDistribute) {
            super(typeToDistribute);
        }
        void DeregisterCallbacksFrom(Meta::Plugin@ plugin) {
            uint[] removeIxs;
            for (uint i = 0; i < callbackPlugins.Length; i++) if (callbackPlugins[i] == plugin.ID) removeIxs.InsertLast(i);
            for (uint i = removeIxs.Length; i --> 0;) {
                callbacks.RemoveAt(i);
                callbackPlugins.RemoveAt(i);
            }
        }
        void OnEvent(PendingEvent@ event) override final {
            auto obj = Preprocess(event.data);
            for (int i = 0; i < int(callbacks.Length); i++)
                try {
                    callbacks[i](obj);
                } catch {
                    NotifyMLHookError("Exception in callback for " + callbackPlugins[i] + " -- it will be disabled.\n\nException details:\n" + getExceptionInfo());
                    callbacks.RemoveAt(i);
                    callbackPlugins.RemoveAt(i);
                    i--;
                }
        }
        ref@ Preprocess(MwFastBuffer<wstring>&in data) {
            throw("override Preprocess(data).");
            return null;
        }
        void RegisterCallback(MLFeedFunction@ cb) {
            if (cb is null) throw("cannot register a null callback");
            callbacks.InsertLast(cb);
            callbackPlugins.InsertLast(Meta::ExecutingPlugin().ID);
        }
    }
    shared class PendingEvent {
        MwFastBuffer<wstring> data;
        string                type;
        PendingEvent(const string&in _t, MwFastBuffer<wstring>&in _d) {
            type = _t;
            data = _d;
        }
    }
}
