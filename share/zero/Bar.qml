import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower

PanelWindow {
    id: bar
    required property var shell
    required property var menu
    readonly property var theme: shell.theme
    visible: shell.settings.bar !== false
    anchors { left: true; right: true; top: true }
    implicitHeight: 28
    color: shell.tint(theme.bg, shell.settings.opacity ? .90 : 1)
    WlrLayershell.namespace: "frost-zero-bar"
    WlrLayershell.layer: WlrLayer.Top

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int current: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : 1
    readonly property var spaces: {
        const ids = new Set([1, 2, 3, 4, 5])
        for (const w of Hyprland.workspaces.values) if (w.id > 0) ids.add(w.id)
        return [...ids].sort((a, b) => a - b)
    }
    function space(id) { return Hyprland.workspaces.values.find(w => w.id === id) }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    // A place on the bar. Everything on it can be pressed.
    component Spot: Item {
        id: spot
        property string glyph
        property string text
        property color ink: bar.theme.fg
        signal pressed(int button)
        signal turned(int step)
        height: bar.implicitHeight; width: line.width + 16
        Rectangle { anchors.fill: parent; color: bar.theme.accent; opacity: touch.containsMouse ? .16 : 0 }
        Row {
            id: line
            anchors.centerIn: parent; spacing: 6
            Glyph { shell: bar.shell; visible: !!spot.glyph; text: spot.glyph; color: touch.containsMouse ? bar.theme.accent : spot.ink; height: spot.height; width: 15 }
            Words { shell: bar.shell; visible: !!spot.text; text: spot.text; color: touch.containsMouse ? bar.theme.accent : spot.ink; height: spot.height }
        }
        MouseArea {
            id: touch
            anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: event => spot.pressed(event.button)
            onWheel: event => spot.turned(event.angleDelta.y > 0 ? 1 : -1)
        }
    }

    Row {
        id: left
        anchors { left: parent.left; leftMargin: 4 }
        Spot { glyph: "\uf2dc"; ink: bar.theme.accent; onPressed: button => bar.menu.toggle(button === Qt.RightButton ? "system" : "main") }
        Repeater {
            model: bar.spaces
            Item {
                id: tile
                required property int modelData
                readonly property var space: bar.space(modelData)
                readonly property bool here: modelData === bar.current
                readonly property bool used: !!space && space.toplevels.values.length > 0
                width: 24; height: bar.implicitHeight
                Rectangle { anchors.fill: parent; color: bar.theme.accent; opacity: tile.here ? .18 : over.containsMouse ? .1 : 0 }
                Rectangle {
                    anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
                    width: tile.here ? parent.width : 0; height: 2; color: bar.theme.accent
                    Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                }
                Words {
                    shell: bar.shell; anchors.centerIn: parent; text: tile.modelData % 10
                    font.bold: tile.here
                    color: tile.space && tile.space.urgent ? bar.theme.red : tile.here ? bar.theme.accent : tile.used ? bar.theme.fg : bar.theme.muted
                }
                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; onClicked: bar.shell.hypr("hl.dsp.focus({ workspace = " + tile.modelData + " })") }
            }
        }
        Words {
            shell: bar.shell; height: bar.implicitHeight; leftPadding: 14; color: bar.theme.muted
            width: Math.min(implicitWidth, Math.max(0, middle.x - left.x - 24 * bar.spaces.length - 60))
            text: Hyprland.activeToplevel && Hyprland.focusedWorkspace && Hyprland.activeToplevel.workspace === Hyprland.focusedWorkspace ? Hyprland.activeToplevel.title : ""
        }
    }

    Row {
        id: middle
        anchors.horizontalCenter: parent.horizontalCenter
        Spot {
            property bool full: false
            text: Qt.formatDateTime(clock.date, full ? "d MMMM yyyy" : "dddd HH:mm")
            onPressed: button => { if (button === Qt.RightButton) bar.menu.toggle("reminder"); else full = !full }
        }
        Spot { visible: bar.shell.recording; glyph: "\uf111"; ink: bar.theme.red; onPressed: bar.shell.zero("record", "stop") }
        Spot { visible: bar.shell.quiet; glyph: "\uf1f6"; ink: bar.theme.muted; onPressed: bar.shell.quiet = false }
        Spot { visible: bar.shell.awake; glyph: "\uf0f4"; ink: bar.theme.yellow; onPressed: bar.shell.awake = false }
        Spot { visible: bar.shell.reminders.length > 0; glyph: "\uf252"; text: bar.shell.reminders.length; ink: bar.theme.yellow; onPressed: bar.menu.toggle("reminder") }
        Spot {
            visible: update.text().trim() !== ""
            glyph: "\uf019"; ink: bar.theme.green; onPressed: bar.shell.run(["/usr/lib/frost/update-manager"])
            FileView { id: update; path: "/run/frost/update"; watchChanges: true; onFileChanged: reload(); printErrors: false }
        }
    }

    Row {
        anchors { right: parent.right; rightMargin: 4 }
        Spot {                              // the tray stays folded until it is needed
            id: drawer
            property bool open: false
            visible: SystemTray.items.values.length > 0
            glyph: open ? "\uf105" : "\uf104"; ink: bar.theme.muted
            onPressed: open = !open
        }
        Repeater {
            model: SystemTray.items
            Item {
                id: tray
                required property var modelData
                visible: drawer.open; width: 24; height: bar.implicitHeight
                IconImage { anchors.centerIn: parent; implicitSize: 14; source: tray.modelData.icon }
                MouseArea {
                    anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: event => {
                        if (event.button === Qt.RightButton || tray.modelData.onlyMenu) {
                            const at = tray.mapToItem(null, 0, bar.height)
                            tray.modelData.display(bar, at.x, at.y)
                        } else tray.modelData.activate()
                    }
                }
            }
        }
        Spot {
            readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi && d.connected)
            readonly property bool wired: Networking.devices.values.some(d => d.type !== DeviceType.Wifi && d.connected)
            readonly property var net: wifi ? wifi.networks.values.find(n => n.connected) : null
            glyph: wired ? "\uf0e8" : wifi ? "\uf1eb" : "\uf127"
            text: net ? net.name : ""
            ink: wired || wifi ? bar.theme.fg : bar.theme.muted
            onPressed: bar.menu.toggle("wifi")
        }
        Spot {
            readonly property var sound: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
            glyph: !sound || sound.muted ? "\uf026" : sound.volume < .5 ? "\uf027" : "\uf028"
            text: sound && !sound.muted ? Math.round(sound.volume * 100) + "%" : ""
            ink: sound && !sound.muted ? bar.theme.fg : bar.theme.muted
            onPressed: button => { if (button === Qt.LeftButton) bar.menu.toggle("audio"); else if (sound) sound.muted = !sound.muted }
            onTurned: step => { if (sound) { sound.muted = false; sound.volume = Math.max(0, Math.min(1, sound.volume + step * .05)) } }
        }
        Spot {
            glyph: "\uf2db"; text: load.busy + "%"
            ink: load.busy > 85 ? bar.theme.red : bar.theme.fg
            onPressed: bar.shell.terminal("command -v btop >/dev/null && exec btop; exec top", "Activity")
            FileView {
                id: load
                property int busy: 0
                property var last: null
                path: "/proc/stat"
                onLoaded: {
                    const n = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
                    const total = n.reduce((a, b) => a + b, 0), idle = n[3] + n[4]
                    if (last && total > last[0]) busy = Math.round(100 * (1 - (idle - last[1]) / (total - last[0])))
                    last = [total, idle]
                }
            }
            Timer { interval: 3000; repeat: true; running: bar.visible; onTriggered: load.reload() }
        }
        Spot {
            readonly property var battery: UPower.displayDevice
            readonly property int charge: visible ? Math.round(battery.percentage * 100) : 100
            readonly property bool charging: visible && (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged)
            visible: !!battery && battery.ready && battery.isLaptopBattery
            glyph: charging ? "\uf0e7" : charge > 85 ? "\uf240" : charge > 60 ? "\uf241" : charge > 35 ? "\uf242" : charge > 12 ? "\uf243" : "\uf244"
            text: charge + "%"
            ink: charging ? bar.theme.green : charge <= 10 ? bar.theme.red : charge <= 20 ? bar.theme.yellow : bar.theme.fg
            onPressed: bar.menu.toggle("system")
        }
        Spot { glyph: "\uf011"; ink: bar.theme.muted; onPressed: bar.menu.toggle("system") }
    }
}
