// Volume and brightness, shown for a moment when they change.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire

PanelWindow {
    id: osd
    required property var shell
    readonly property var theme: shell.theme
    property string glyph
    property real level: 0
    property bool ready: false
    screen: shell.screen
    anchors.bottom: true
    margins.bottom: 70
    implicitWidth: 300; implicitHeight: 46
    exclusionMode: ExclusionMode.Ignore
    visible: false
    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: "frost-zero-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    function show(glyph, level) { if (!ready) return; osd.glyph = glyph; osd.level = Math.min(1, level); visible = true; hide.restart() }
    Timer { id: hide; interval: 1300; onTriggered: osd.visible = false }
    Timer { interval: 2500; running: true; onTriggered: osd.ready = true }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var sound: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property string heard: sound ? sound.volume.toFixed(2) + sound.muted : ""
    onHeardChanged: if (sound) show(sound.muted ? "\uf026" : sound.volume < .5 ? "\uf027" : "\uf028", sound.muted ? 0 : sound.volume)

    // The first screen with a brightness of its own.
    Process {
        running: true
        command: ["sh", "-c", "for d in /sys/class/backlight/*; do [ -e $d/brightness ] && echo $d && cat $d/max_brightness && break; done"]
        stdout: StdioCollector { onStreamFinished: { const [path, top] = text.trim().split("\n"); if (path) { light.top = Number(top); light.path = path + "/brightness" } } }
    }
    FileView {
        id: light
        property real top: 1
        property real last: -1
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: { const now = Number(text()) / top; if (last >= 0 && now !== last) osd.show("\uf185", Math.pow(now, .25)); last = now }
    }

    Rectangle {
        anchors.fill: parent; radius: osd.shell.corner
        color: osd.shell.tint(osd.theme.bg, .95); border { width: 2; color: osd.theme.accent }
        Glyph { shell: osd.shell; x: 14; width: 20; height: parent.height; text: osd.glyph; font.pixelSize: 17; color: osd.theme.accent }
        Rectangle {
            x: 46; width: 186; height: 6; anchors.verticalCenter: parent.verticalCenter; color: osd.theme.panel
            Rectangle { width: parent.width * osd.level; height: parent.height; color: osd.theme.accent; Behavior on width { NumberAnimation { duration: 90 } } }
        }
        Words { shell: osd.shell; anchors { right: parent.right; rightMargin: 14 } height: parent.height; text: Math.round(osd.level * 100) + "%" }
    }
}
