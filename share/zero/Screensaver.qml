// The name falls as snow, freezes in place, glows and melts away again.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: saver
    required property var shell
    visible: shell.saver
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#000000"
    WlrLayershell.namespace: "frost-zero-saver"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    onVisibleChanged: if (visible) { armed = false; arm.restart(); show.begin() }
    property bool armed: false
    Timer { id: arm; interval: 700; onTriggered: saver.armed = true }
    function leave() { if (armed) shell.saver = false }

    // Put your own text in ~/.config/frost-zero/logo.txt.
    FileView { id: own; path: saver.shell.config + "/logo.txt"; printErrors: false; blockLoading: true }
    readonly property string logo: own.text().trim() ? own.text().replace(/\s+$/, "") : [
        "███████╗██████╗  ██████╗ ███████╗████████╗",
        "██╔════╝██╔══██╗██╔═══██╗██╔════╝╚══██╔══╝",
        "█████╗  ██████╔╝██║   ██║███████╗   ██║   ",
        "██╔══╝  ██╔══██╗██║   ██║╚════██║   ██║   ",
        "██║     ██║  ██║╚██████╔╝███████║   ██║   ",
        "╚═╝     ╚═╝  ╚═╝ ╚═════╝ ╚══════╝   ╚═╝   "].join("\n")

    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.BlankCursor; onPositionChanged: saver.leave(); onPressed: saver.leave() }
    Item { focus: true; Keys.onPressed: saver.leave() }
    Canvas {
        id: show
        anchors.fill: parent
        property var bits: []
        property var snow: []
        property real time: 0
        readonly property real cell: Math.max(9, Math.min(24, width / 90))
        onWidthChanged: begin()
        onHeightChanged: begin()
        function begin() {
            const lines = saver.logo.split("\n"), wide = Math.max(...lines.map(l => l.length))
            const left = (width - wide * cell * .6) / 2, top = (height - lines.length * cell * 1.18) / 2
            const list = []
            lines.forEach((line, row) => { for (let i = 0; i < line.length; i++) if (line[i] !== " ") list.push({
                c: line[i], x: left + i * cell * .6, y: top + (row + 1) * cell * 1.18, wait: Math.random() * 2.6 + (lines.length - row) * .16,
                drift: Math.random() * 90 - 45, melt: Math.random() * 2, k: i / wide}) })
            bits = list
            snow = Array.from({length: 70}, () => ({x: Math.random() * width, y: Math.random() * height, v: 12 + Math.random() * 42, s: Math.random() * 6}))
            time = 0
        }
        Timer { interval: 50; repeat: true; running: saver.visible; onTriggered: { show.time += .05; if (show.time > 17) show.begin(); show.requestPaint() } }
        onPaint: {
            const c = getContext("2d"), t = time, theme = saver.shell.theme
            const a = Qt.color(theme.accent), b = Qt.color(theme.accent2)
            c.clearRect(0, 0, width, height)
            c.fillStyle = saver.shell.tint("#ffffff", .22)
            for (const f of snow) {
                f.y += f.v * .05; if (f.y > height) { f.y = -4; f.x = Math.random() * width }
                c.fillRect(f.x + Math.sin(t + f.s) * 9, f.y, 2, 2)
            }
            c.font = cell + "px 'JetBrains Mono'"
            for (const p of bits) {
                const on = Math.max(0, Math.min(1, (t - p.wait) / 1.7)), off = Math.max(0, (t - 13 - p.melt) / 1.6)
                if (!on || off >= 1) continue
                const ease = 1 - Math.pow(1 - on, 3), mix = .5 + .5 * Math.sin(p.k * 5 - t * 1.1)
                const y = p.y - (1 - ease) * (p.y + 30) + off * off * (height - p.y + 20)
                c.fillStyle = Qt.rgba(a.r + (b.r - a.r) * mix, a.g + (b.g - a.g) * mix, a.b + (b.b - a.b) * mix, (.25 + .75 * on) * (1 - off * .7))
                c.fillText(on < .82 ? "*" : p.c, p.x + (1 - ease) * p.drift + off * p.drift * .4, y)
            }
        }
    }
}
