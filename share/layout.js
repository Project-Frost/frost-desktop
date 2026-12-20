// KWin scripting bridge. Only expose ordinary application windows.
const call = (method, ...args) => callDBus("org.frost.Desktop", "/Desktop", "org.frost.Desktop", method, ...args);
const clients = () => workspace.windowList().filter(w => w.normalWindow && !w.skipTaskbar);
function publish() {
    call("Windows", JSON.stringify(clients().map(w => ({
        id: String(w.internalId), title: w.caption, app: String(w.resourceClass),
        active: w.active, minimized: w.minimized, pid: w.pid
    }))));
}
function watch(w) {
    if (!w.normalWindow) return;
    w.captionChanged.connect(publish);
    w.minimizedChanged.connect(publish);
    publish();
}
function next() {
    call("Next", function(raw) {
        try {
            const action = JSON.parse(raw);
            for (const w of clients()) {
                const id = String(w.internalId);
                if (action.hide && action.hide.includes(id)) w.minimized = true;
                if (id !== action.id) continue;
                if (action.toggle && w.active && !w.minimized) w.minimized = true;
                else {
                    w.minimized = false;
                    if (action.full) w.fullScreen = true;
                    workspace.activeWindow = w;
                }
            }
        } finally { next(); }
    });
}
workspace.windowAdded.connect(watch);
workspace.windowRemoved.connect(publish);
workspace.windowActivated.connect(publish);
clients().forEach(watch);
registerShortcut("FrostReturn", "Return to Frost", "Meta+Shift+F", () => call("Switch", "frost"));
registerShortcut("FrostTerminal", "Open Frost terminal", "Ctrl+Alt+T", () => call("Launch", "terminal"));
registerShortcut("FrostSearch", "Find applications", "Meta+Space", () => call("Launch", "launcher"));
publish();
next();
