import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: menu
    required property var shell
    property alias pane: glass
    property bool all: false
    property bool power: false
    property int chosen: 0
    width: 462; height: 590
    readonly property string query: field.text.trim().toLowerCase()
    readonly property var favourites: [["firefox", "chromium"], ["frost-store"], ["org.gnome.Nautilus", "org.kde.dolphin", "frost-files"], ["kitty", "foot"], ["frost-music"],
        ["frost-notes"], ["frost-calc"], ["frost-weather"], ["frost-game"], ["steam"], ["org.mozilla.Thunderbird", "thunderbird"], ["libreoffice-startcenter"]]
        .map(n => shell.entry(n)).filter(a => a).slice(0, 9)
    readonly property var found: {
        if (!query) return []
        const rank = a => {
            const name = a.name.toLowerCase()
            if (name.startsWith(query)) return 0
            if (name.includes(query)) return 1
            return `${a.genericName} ${a.comment} ${a.id} ${(a.keywords || []).join(" ")}`.toLowerCase().includes(query) ? 2 : 9
        }
        return shell.programs.map(a => [rank(a), a]).filter(p => p[0] < 9).sort((a, b) => a[0] - b[0]).map(p => p[1])
    }
    readonly property var rows: query ? found : all ? shell.programs : favourites
    onRowsChanged: chosen = 0
    onVisibleChanged: if (visible) { field.text = ""; all = false; power = false; field.forceActiveFocus() }
    function act(command) { shell.run(command) }

    Glass { id: glass; anchors { fill: parent; topMargin: 30 } radius: 7; tint: "#2f639c"; strength: .66 }
    MouseArea { anchors.fill: glass }

    Rectangle {
        anchors { left: glass.left; top: glass.top; bottom: glass.bottom; margins: 8; bottomMargin: 50 }
        width: 252; radius: 4; color: "#fbfdff"; border { width: 1; color: "#b0102238" }
        ListView {
            id: list
            anchors { left: parent.left; right: parent.right; top: parent.top; bottom: more.top; margins: 6 }
            clip: true; model: menu.rows; boundsBehavior: Flickable.StopAtBounds
            currentIndex: menu.chosen
            delegate: Row7 {
                required property var modelData
                required property int index
                width: list.width
                iconSize: menu.all || menu.query ? 20 : 32
                text: modelData.name; source: menu.shell.icon(modelData.icon)
                chosen: !!menu.query && index === menu.chosen
                onClicked: menu.shell.start(modelData)
            }
            Label { visible: !!menu.query && !menu.found.length; anchors.horizontalCenter: parent.horizontalCenter; y: 18; text: "No items match your search."; color: "#5a6b7f" }
            Rectangle {                     // scroll bar
                visible: list.contentHeight > list.height
                anchors.right: parent.right; width: 5; radius: 2; color: "#90a5b8cc"
                y: list.visibleArea.yPosition * list.height; height: list.visibleArea.heightRatio * list.height
            }
        }
        Item {
            id: more
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 6 }
            height: menu.query ? 0 : 36; visible: !menu.query
            Rectangle { width: parent.width - 20; height: 1; x: 10; color: "#d3dfeb" }
            Row7 {
                y: 4; width: parent.width; iconSize: 16; implicitHeight: 30; strong: true
                text: menu.all ? "◂   Back" : "▸   All Programs"
                onClicked: { menu.all = !menu.all; field.forceActiveFocus() }
            }
        }
    }
    Rectangle {
        anchors { left: glass.left; bottom: glass.bottom; margins: 10; bottomMargin: 12 }
        width: 248; height: 28; radius: 2; color: "white"; border { width: 1; color: "#90102238" }
        TextInput {
            id: field
            anchors { fill: parent; leftMargin: 9; rightMargin: 28 }
            verticalAlignment: TextInput.AlignVCenter; clip: true; color: "#1b2733"
            font { family: "Noto Sans"; pixelSize: 13 }
            Label { visible: !field.text; anchors.fill: parent; text: "Search programs"; color: "#7c8894"; font.italic: true }
            Keys.onEscapePressed: menu.shell.popup = ""
            Keys.onDownPressed: menu.chosen = Math.min(menu.chosen + 1, menu.rows.length - 1)
            Keys.onUpPressed: menu.chosen = Math.max(menu.chosen - 1, 0)
            onAccepted: if (menu.query && menu.found.length) menu.shell.start(menu.found[menu.chosen])
        }
        IconImage { anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter } implicitSize: 16; source: menu.shell.icon("edit-find") }
    }

    // ---- right side
    Rectangle {                             // the picture that stands out at the top
        x: 330; y: 0; width: 64; height: 64; radius: 6
        color: "#60ffffff"; border { width: 1; color: "#c0102238" }
        Rectangle {
            anchors { fill: parent; margins: 6 }
            border { width: 1; color: "#80102238" }
            gradient: Gradient { GradientStop { position: 0; color: "#9fd8ff" } GradientStop { position: 1; color: "#2f78bd" } }
            Image { anchors.centerIn: parent; width: 44; height: 44; sourceSize: Qt.size(88, 88); source: "orb.svg" }
        }
    }
    Column {
        x: 270; y: 72; width: 184
        Repeater {
            model: [[Quickshell.env("USER") || "User", "home"], ["Documents", "DOCUMENTS"], ["Pictures", "PICTURES"], ["Music", "MUSIC"], ["Videos", "VIDEOS"], null,
                    ["Games", ["frost-game"]], ["Computer", "/"], null,
                    ["Control Panel", ["systemsettings"]], ["Frost Store", ["frost-store"]], ["Update Manager", ["/usr/lib/frost/update-manager"]], ["Run…", "run"]]
            Item {
                id: line
                required property var modelData
                width: 184; height: modelData ? 34 : 9
                Rectangle { visible: !line.modelData; y: 4; x: 6; width: 172; height: 1; color: "#60ffffff" }
                Row7 {
                    visible: !!line.modelData
                    anchors.fill: parent; light: true; iconSize: 16
                    text: line.modelData ? line.modelData[0] : ""
                    onClicked: {
                        const to = line.modelData[1]
                        if (Array.isArray(to)) menu.act(to)
                        else if (to === "home") menu.shell.open(menu.shell.home)
                        else if (to === "run") menu.shell.popup = "run"
                        else if (to.startsWith("/")) menu.shell.open(to)
                        else menu.act(["sh", "-c", 'xdg-open "$(xdg-user-dir ' + to + ')"'])
                    }
                }
            }
        }
    }
    Row {
        anchors { right: glass.right; rightMargin: 14; bottom: glass.bottom; bottomMargin: 12 }
        component Push: Rectangle {
            property string text
            signal clicked()
            height: 28; radius: 3; border { width: 1; color: "#c0102238" }
            gradient: Gradient {
                GradientStop { position: 0; color: hit.containsMouse ? "#c0d8f0ff" : "#80ffffff" }
                GradientStop { position: .5; color: hit.containsMouse ? "#9080c4f5" : "#38ffffff" }
                GradientStop { position: 1; color: hit.containsMouse ? "#c0b5e4ff" : "#58ffffff" }
            }
            Label { anchors.centerIn: parent; text: parent.text; color: "white"; style: Text.Raised; styleColor: "#80102038" }
            MouseArea { id: hit; anchors.fill: parent; hoverEnabled: true; onClicked: parent.clicked() }
        }
        Push { width: 96; text: "Shut down"; onClicked: menu.act(["loginctl", "poweroff"]) }
        Push { width: 24; text: "▸"; onClicked: menu.power = !menu.power }
    }
    Rectangle {
        visible: menu.power
        anchors { right: glass.right; rightMargin: 14; bottom: glass.bottom; bottomMargin: 44 }
        width: 150; height: choices.height + 6; color: "#f4f7fa"; border { width: 1; color: "#8795a5" }
        Column {
            id: choices
            x: 3; y: 3; width: parent.width - 6
            Repeater {
                model: [["Log off", ["gdbus", "call", "--session", "--dest", "org.kde.KWin", "--object-path", "/Session", "--method", "org.kde.KWin.Session.quit"]],
                        ["Lock", ["gdbus", "call", "--session", "--dest", "org.freedesktop.ScreenSaver", "--object-path", "/ScreenSaver", "--method", "org.freedesktop.ScreenSaver.Lock"]],
                        ["Restart", ["loginctl", "reboot"]], ["Sleep", ["loginctl", "suspend"]]]
                Row7 {
                    required property var modelData
                    width: choices.width; iconSize: 16; implicitHeight: 28; text: modelData[0]
                    onClicked: menu.act(modelData[1])
                }
            }
        }
    }
}
