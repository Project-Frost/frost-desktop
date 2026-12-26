import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire

PanelWindow {
    id: bar
    required property var shell
    readonly property int thick: 40
    anchors { left: true; right: true; bottom: true }
    implicitHeight: 54                   // the Start button rises above the bar
    exclusiveZone: thick
    color: "transparent"
    WlrLayershell.namespace: "frost-retro-taskbar"
    WlrLayershell.layer: WlrLayer.Top
    mask: Region { item: strip; Region { item: orb } }
    BackgroundEffect.blurRegion: Region { item: strip }

    // Pinned apps first, then the rest in the order they were opened.
    readonly property var pinned: [["firefox", "chromium", "google-chrome", "org.gnome.Epiphany"], ["org.gnome.Nautilus", "org.kde.dolphin", "frost-files"],
                                   ["frost-store"], ["kitty", "foot"]].map(n => shell.entry(n)).filter(a => a)
    readonly property var groups: {
        const list = pinned.map(a => ({key: a.id, app: a, windows: []}))
        for (const w of shell.windows) {
            const app = shell.appOf(w), key = app ? app.id : w.app || w.kind
            let group = list.find(g => g.key === key)
            if (!group) { group = {key: key, app: app, windows: []}; list.push(group) }
            group.windows.push(w)
        }
        return list
    }
    property var card: null              // the group whose windows are listed above the bar
    property Item cardOver: null

    SystemClock { id: clock; precision: SystemClock.Minutes }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    Rectangle {
        id: strip
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: bar.thick
        gradient: Gradient {
            GradientStop { position: 0; color: "#8fb9dcff" }
            GradientStop { position: .06; color: "#6cb4d6f5" }
            GradientStop { position: .48; color: "#6a6f9dcb" }
            GradientStop { position: .52; color: "#7a31639a" }
            GradientStop { position: 1; color: "#7a4a83ba" }
        }
        Rectangle { width: parent.width; height: 1; color: "#b0102238" }
        Rectangle { y: 1; width: parent.width; height: 1; color: "#80ffffff" }
        MouseArea {
            anchors.fill: parent; acceptedButtons: Qt.RightButton
            onClicked: event => bar.shell.toggle("bar", bar.screen, {x: event.x, y: bar.screen.height - bar.thick})
        }
    }

    Image {
        id: orb
        x: 3; y: 0; width: 54; height: 54
        sourceSize: Qt.size(108, 108)
        source: bar.shell.popup === "start" || press.pressed ? "orb-pressed.svg" : press.containsMouse ? "orb-hover.svg" : "orb.svg"
        MouseArea { id: press; anchors.fill: parent; hoverEnabled: true; onClicked: bar.shell.toggle("start", bar.screen) }
    }

    Row {
        id: tasks
        anchors { left: orb.right; leftMargin: 9; bottom: parent.bottom }
        height: bar.thick; spacing: 3
        Repeater {
            model: ScriptModel { values: bar.groups; objectProp: "key" }
            Item {
                id: task
                required property var modelData
                readonly property var open: modelData.windows
                readonly property bool active: open.some(w => w.active)
                readonly property bool alert: open.some(w => w.alert)
                width: open.length > 1 ? 66 : 60; height: bar.thick
                Rectangle {                 // a second edge when the app has several windows
                    visible: task.open.length > 1
                    anchors { fill: parent; topMargin: 3; bottomMargin: 2 }
                    radius: 3; color: "#30ffffff"; border { width: 1; color: "#90102238" }
                }
                Rectangle {
                    anchors { fill: parent; topMargin: 3; bottomMargin: 2; rightMargin: task.open.length > 1 ? 5 : 0 }
                    radius: 3
                    visible: task.open.length > 0 || touch.containsMouse
                    border { width: 1; color: "#a0102238" }
                    gradient: Gradient {
                        GradientStop { position: 0; color: task.alert ? "#d0ffc36a" : task.active ? "#c8ffffff" : touch.containsMouse ? "#a0ffffff" : "#58ffffff" }
                        GradientStop { position: .5; color: task.alert ? "#90ff9d2e" : task.active ? "#80e4f3ff" : touch.containsMouse ? "#60c8e8ff" : "#22ffffff" }
                        GradientStop { position: 1; color: task.alert ? "#c0ffd08a" : task.active ? "#b0ffffff" : touch.containsMouse ? "#b0a9deff" : "#3cffffff" }
                    }
                    Rectangle { anchors { fill: parent; margins: 1 } radius: 2; color: "transparent"; border { width: 1; color: "#70ffffff" } }
                }
                IconImage {
                    anchors.centerIn: parent; anchors.horizontalCenterOffset: task.open.length > 1 ? -2 : 0
                    anchors.verticalCenterOffset: touch.pressed ? 1 : 0
                    implicitSize: 30; asynchronous: true
                    source: bar.shell.icon(task.modelData.app ? task.modelData.app.icon : task.modelData.key)
                }
                MouseArea {
                    id: touch
                    anchors.fill: parent; hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onEntered: { leave.stop(); bar.cardOver = task; bar.card = task.modelData }
                    onExited: leave.restart()
                    onClicked: event => {
                        bar.shell.popup = ""
                        if (event.button === Qt.MiddleButton || !task.open.length) { bar.card = null; bar.shell.start(task.modelData.app) }
                        else if (task.open.length === 1) bar.shell.tell({id: task.open[0].id, toggle: true})
                    }
                }
            }
        }
    }
    Timer { id: leave; interval: 260; onTriggered: if (!cardHover.hovered) bar.card = null }

    PopupWindow {
        id: list
        readonly property var group: bar.card ? bar.groups.find(g => g.key === bar.card.key) || bar.card : null
        anchor.window: bar
        anchor.rect.x: bar.cardOver ? tasks.x + bar.cardOver.x + bar.cardOver.width / 2 - width / 2 : 0
        anchor.rect.y: bar.height - bar.thick - height - 4
        visible: !!group && bar.shell.popup === ""
        color: "transparent"
        implicitWidth: 250
        implicitHeight: rows.height + 16
        BackgroundEffect.blurRegion: Region { item: pane; radius: 7 }
        HoverHandler { id: cardHover; onHoveredChanged: hovered ? leave.stop() : leave.restart() }
        Glass { id: pane; anchors.fill: parent }
        Column {
            id: rows
            x: 8; y: 8; width: parent.width - 16
            Label {
                visible: !!list.group && !list.group.windows.length
                width: parent.width; height: 26; horizontalAlignment: Text.AlignHCenter
                text: list.group && list.group.app ? list.group.app.name : ""
                color: "white"; style: Text.Raised; styleColor: "#80102038"
            }
            Repeater {
                model: list.group ? list.group.windows : []
                Row7 {
                    id: line
                    required property var modelData
                    width: rows.width; iconSize: 16; implicitHeight: 32; light: true
                    text: modelData.title; chosen: modelData.active
                    source: bar.shell.icon(list.group && list.group.app ? list.group.app.icon : "")
                    onClicked: { bar.shell.tell({id: modelData.id}); bar.card = null }
                    Rectangle {
                        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        width: 20; height: 20; radius: 3
                        color: shut.containsMouse ? "#e0c8301a" : "#40ffffff"; border { width: 1; color: "#80102238" }
                        Label { anchors.centerIn: parent; text: "✕"; color: "white"; font.pixelSize: 11 }
                        MouseArea { id: shut; anchors.fill: parent; hoverEnabled: true; onClicked: bar.shell.tell({id: line.modelData.id, close: true}) }
                    }
                }
            }
        }
    }

    // ---- the corner with the tray, the clock and Show desktop
    Rectangle {
        id: peek
        anchors { right: parent.right; bottom: parent.bottom }
        width: 14; height: bar.thick
        color: show.containsMouse ? "#80ffffff" : "#28ffffff"
        border { width: 1; color: "#90102238" }
        MouseArea { id: show; anchors.fill: parent; hoverEnabled: true; onClicked: bar.shell.tell({desktop: true}) }
    }
    component Spot: Rectangle {
        property bool on: spotTouch.containsMouse
        signal clicked()
        height: bar.thick - 6; radius: 3; anchors.verticalCenter: parent.verticalCenter
        color: on ? "#50ffffff" : "transparent"; border { width: on ? 1 : 0; color: "#80ffffff" }
        MouseArea { id: spotTouch; anchors.fill: parent; hoverEnabled: true; onClicked: parent.clicked() }
    }
    Row {
        anchors { right: peek.left; rightMargin: 4; bottom: parent.bottom }
        height: bar.thick; spacing: 2
        Repeater {
            model: SystemTray.items
            Spot {
                id: tray
                required property var modelData
                width: 26
                IconImage { anchors.centerIn: parent; implicitSize: 18; source: tray.modelData.icon }
                MouseArea {
                    anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: event => {
                        if (event.button === Qt.RightButton || tray.modelData.onlyMenu) {
                            const at = tray.mapToItem(null, 0, 0)
                            tray.modelData.display(bar, at.x, at.y)
                        } else tray.modelData.activate()
                    }
                }
            }
        }
        Spot {
            readonly property var battery: UPower.displayDevice
            visible: !!battery && battery.ready && battery.isLaptopBattery
            width: 46
            Label { anchors.centerIn: parent; color: "white"; font.pixelSize: 12; text: parent.visible ? Math.round(parent.battery.percentage * 100) + "%" : "" }
        }
        Spot {
            width: 28
            IconImage { anchors.centerIn: parent; implicitSize: 18; source: bar.shell.icon(network.up ? "network-wired" : "network-disconnect", "network-wired") }
            onClicked: bar.shell.run(["systemsettings", "kcm_networkmanagement"])
            Process {
                id: network
                property bool up: true
                command: ["nmcli", "-t", "-f", "STATE", "general"]
                stdout: StdioCollector { onStreamFinished: network.up = text.trim().startsWith("connected") }
            }
            Timer { interval: 8000; repeat: true; running: true; triggeredOnStart: true; onTriggered: network.running = true }
        }
        Spot {
            readonly property var sound: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
            width: 28
            IconImage {
                anchors.centerIn: parent; implicitSize: 18
                source: bar.shell.icon(!parent.sound || parent.sound.muted ? "audio-volume-muted" : parent.sound.volume < .34 ? "audio-volume-low" : parent.sound.volume < .67 ? "audio-volume-medium" : "audio-volume-high")
            }
            onClicked: bar.shell.toggle("volume", bar.screen)
            WheelHandler { onWheel: event => { if (parent.sound) parent.sound.volume = Math.max(0, Math.min(1, parent.sound.volume + (event.angleDelta.y > 0 ? .05 : -.05))) } }
        }
        Spot {
            width: 82
            Column {
                anchors.centerIn: parent
                Label { anchors.horizontalCenter: parent.horizontalCenter; color: "white"; font.pixelSize: 12; text: Qt.formatTime(clock.date, "hh:mm") }
                Label { anchors.horizontalCenter: parent.horizontalCenter; color: "white"; font.pixelSize: 12; text: Qt.formatDate(clock.date, "dd.MM.yyyy") }
            }
            onClicked: bar.shell.toggle("calendar", bar.screen)
        }
    }
}
