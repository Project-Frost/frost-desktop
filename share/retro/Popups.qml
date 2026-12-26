// Everything that opens over the desktop and closes with a click beside it.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire

PanelWindow {
    id: cover
    required property var shell
    readonly property string kind: shell.popup
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    margins.bottom: 40
    visible: kind !== ""
    color: "transparent"
    WlrLayershell.namespace: "frost-retro-popups"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    BackgroundEffect.blurRegion: Region {
        item: cover.kind === "start" ? start.pane : cover.kind === "volume" ? volume : cover.kind === "calendar" ? calendar : cover.kind === "run" ? run : null
        radius: 7
    }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: cover.shell.popup = "" }
    Item { focus: cover.kind !== "start" && cover.kind !== "run"; Keys.onEscapePressed: cover.shell.popup = "" }

    StartMenu {
        id: start
        shell: cover.shell
        visible: cover.kind === "start"
        anchors { left: parent.left; bottom: parent.bottom }
    }
    // The tip of the Start button, which stands in front of the menu.
    Image { visible: start.visible; x: 3; y: cover.height - 14; width: 54; height: 54; sourceSize: Qt.size(108, 108); source: "orb-pressed.svg" }

    Glass {
        id: volume
        visible: cover.kind === "volume"
        anchors { right: parent.right; rightMargin: 60; bottom: parent.bottom; bottomMargin: 6 }
        width: 84; height: 250
        readonly property var sound: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
        MouseArea { anchors.fill: parent }
        Rectangle {
            anchors { fill: parent; margins: 7 }
            color: "#f7fafd"; border { width: 1; color: "#90102238" }
            Item {
                id: slide
                anchors { top: parent.top; topMargin: 18; bottom: number.top; bottomMargin: 12; horizontalCenter: parent.horizontalCenter }
                width: 40
                readonly property real level: volume.sound ? Math.min(1, volume.sound.volume) : 0
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 5; height: parent.height; radius: 2; color: "#dfe5ec"; border { width: 1; color: "#aab4bf" } }
                Rectangle { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } width: 5; height: parent.height * slide.level; radius: 2; color: "#3d9be0" }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: (parent.height - height) * (1 - slide.level); width: 24; height: 12; radius: 3
                    border { width: 1; color: "#5b7189" }
                    gradient: Gradient { GradientStop { position: 0; color: "#ffffff" } GradientStop { position: 1; color: "#c9d8e8" } }
                }
                MouseArea {
                    anchors.fill: parent
                    function set(y) { if (volume.sound) { volume.sound.muted = false; volume.sound.volume = Math.max(0, Math.min(1, 1 - (y - 6) / (height - 12))) } }
                    onPressed: event => set(event.y)
                    onPositionChanged: event => set(event.y)
                }
            }
            Label { id: number; anchors { bottom: mute.top; bottomMargin: 6; horizontalCenter: parent.horizontalCenter } text: volume.sound ? Math.round(slide.level * 100) + "%" : "No sound" ; font.pixelSize: 12 }
            Row7 {
                id: mute
                anchors { bottom: parent.bottom; left: parent.left; right: parent.right; margins: 3 }
                iconSize: 16; implicitHeight: 26; text: volume.sound && volume.sound.muted ? "Unmute" : "Mute"
                onClicked: if (volume.sound) volume.sound.muted = !volume.sound.muted
            }
        }
    }

    Glass {
        id: calendar
        visible: cover.kind === "calendar"
        anchors { right: parent.right; rightMargin: 8; bottom: parent.bottom; bottomMargin: 6 }
        width: 300; height: 262
        property int shift: 0
        onVisibleChanged: shift = 0
        SystemClock { id: clock; precision: SystemClock.Minutes }
        readonly property date first: new Date(clock.date.getFullYear(), clock.date.getMonth() + shift, 1)
        readonly property int lead: (first.getDay() + 6) % 7
        MouseArea { anchors.fill: parent }
        Rectangle {
            anchors { fill: parent; margins: 7 }
            color: "#f7fafd"; border { width: 1; color: "#90102238" }
            Label {
                id: today
                anchors { top: parent.top; topMargin: 9; horizontalCenter: parent.horizontalCenter }
                text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy"); color: "#1a5fa8"; font.pixelSize: 14
            }
            Row7 { x: 8; y: 34; width: 30; iconSize: 16; text: "‹"; onClicked: calendar.shift-- }
            Row7 { x: parent.width - 38; y: 34; width: 30; iconSize: 16; text: "›"; onClicked: calendar.shift++ }
            Label { y: 38; anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(calendar.first, "MMMM yyyy"); font.bold: true }
            Grid {
                x: 10; y: 64; columns: 7
                Repeater {
                    model: 49
                    Rectangle {
                        required property int index
                        readonly property date day: new Date(calendar.first.getFullYear(), calendar.first.getMonth(), index - 7 - calendar.lead + 1)
                        readonly property bool now: index > 6 && day.toDateString() === clock.date.toDateString()
                        width: 37; height: 25; radius: 3
                        color: now ? "#cfe6fb" : "transparent"; border { width: now ? 1 : 0; color: "#5c9bd6" }
                        Label {
                            anchors.centerIn: parent; font.pixelSize: 12
                            text: parent.index < 7 ? Qt.formatDate(new Date(2024, 0, parent.index + 1), "ddd").slice(0, 2) : parent.day.getDate()
                            color: parent.index < 7 ? "#5a6b7f" : parent.day.getMonth() === calendar.first.getMonth() ? "#1b2733" : "#a9b3be"
                        }
                    }
                }
            }
        }
    }

    // Right click on the desktop or the taskbar.
    Rectangle {
        id: menu
        readonly property bool desktop: cover.kind === "desktop"
        visible: desktop || cover.kind === "bar"
        x: Math.min(cover.shell.popupAt.x, cover.width - width - 4)
        y: Math.min(cover.shell.popupAt.y, cover.height - height - 2)
        width: 232; height: lines.height + 6
        color: "#f4f7fa"; border { width: 1; color: "#8795a5" }
        MouseArea { anchors.fill: parent }
        Column {
            id: lines
            x: 3; y: 3; width: parent.width - 6
            Repeater {
                model: menu.desktop ? [["Open terminal", "utilities-terminal", ["kitty"]], ["Open Files", "folder", ["xdg-open", cover.shell.home]],
                        ["Frost Store", "system-software-install", ["frost-store"]], ["Displays", "video-display", ["systemsettings", "kcm_kscreen"]],
                        ["Settings", "preferences-system", ["systemsettings"]]]
                    : [["System settings", "preferences-system", ["systemsettings"]], ["Open terminal", "utilities-terminal", ["kitty"]], ["Show the desktop", "user-desktop", null]]
                Row7 {
                    required property var modelData
                    width: lines.width; iconSize: 16; implicitHeight: 27
                    text: modelData[0]; source: cover.shell.icon(modelData[1])
                    onClicked: { cover.shell.popup = ""; if (modelData[2]) cover.shell.run(modelData[2]); else cover.shell.tell({desktop: true}) }
                }
            }
        }
    }

    Glass {
        id: run
        visible: cover.kind === "run"
        anchors { left: parent.left; bottom: parent.bottom; margins: 10 }
        width: 400; height: 132
        onVisibleChanged: if (visible) { command.text = ""; command.forceActiveFocus() }
        MouseArea { anchors.fill: parent }
        Label { x: 12; y: 6; text: "Run"; style: Text.Raised; styleColor: "#b0ffffff" }
        Rectangle {
            anchors { fill: parent; margins: 8; topMargin: 30 }
            color: "#f7fafd"; border { width: 1; color: "#90102238" }
            Label { x: 14; y: 12; text: "Type a program, folder or web address and press Enter." }
            Rectangle {
                x: 14; y: 42; width: parent.width - 28; height: 28; color: "white"; border { width: 1; color: "#5c9bd6" }
                TextInput {
                    id: command
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: TextInput.AlignVCenter; clip: true; color: "#1b2733"
                    font { family: "Noto Sans"; pixelSize: 13 }
                    Keys.onEscapePressed: cover.shell.popup = ""
                    onAccepted: {
                        const line = text.trim()
                        if (!line) return
                        if (/^(https?:\/\/|\/|~)/.test(line)) cover.shell.open(line.replace(/^~/, cover.shell.home))
                        else cover.shell.run(["sh", "-c", line])
                    }
                }
            }
        }
    }
}
