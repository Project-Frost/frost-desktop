// Reports windows to the taskbar of Frost Retro and carries out its clicks.
const call = (method, ...args) => callDBus("org.frost.Retro", "/Retro", "org.frost.Retro", method, ...args);
const clients = () => workspace.windowList().filter(w => w.normalWindow && !w.skipTaskbar);
function publish() {
    call("Windows", JSON.stringify(clients().map(w => ({
        id: String(w.internalId), title: w.caption, app: String(w.desktopFileName || w.resourceClass),
        kind: String(w.resourceClass), active: w.active, minimized: w.minimized, alert: w.demandsAttention
    }))));
}
function watch(w) {
    if (!w.normalWindow) return;
    for (const signal of [w.captionChanged, w.minimizedChanged, w.desktopFileNameChanged, w.demandsAttentionChanged])
        if (signal) signal.connect(publish);
    publish();
}
function carry(action) {
    if (action.desktop) { workspace.slotToggleShowDesktop(); return; }
    for (const w of clients()) {
        if (String(w.internalId) !== action.id) continue;
        if (action.close) w.closeWindow();
        else if (action.toggle && w.active && !w.minimized) w.minimized = true;
        else { w.minimized = false; workspace.activeWindow = w; }
    }
}
function next() {
    call("Next", raw => {
        try { carry(JSON.parse(raw)); } finally { next(); }
    });
}
workspace.windowAdded.connect(watch);
workspace.windowRemoved.connect(publish);
workspace.windowActivated.connect(publish);
clients().forEach(watch);
registerShortcut("FrostRetroStart", "Open the Start menu", "Meta", () => call("Key", "start"));
registerShortcut("FrostRetroStart2", "Open the Start menu (second key)", "Meta+Space", () => call("Key", "start"));
registerShortcut("FrostRetroFiles", "Open Files", "Meta+E", () => call("Key", "files"));
registerShortcut("FrostRetroRun", "Run a command", "Meta+R", () => call("Key", "run"));
registerShortcut("FrostRetroTerminal", "Open a terminal", "Ctrl+Alt+T", () => call("Key", "terminal"));
publish();
next();
