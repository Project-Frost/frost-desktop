// Wallpaper, icons and the clock gadget.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: desk
    required property var shell
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#1c5fa8"
    WlrLayershell.namespace: "frost-retro-desktop"
    WlrLayershell.layer: WlrLayer.Background
    property var files: []
    property string picked: ""
    Image { anchors.fill: parent; source: "wallpaper.jpg"; fillMode: Image.PreserveAspectCrop; asynchronous: true }
    MouseArea {
        anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => {
            desk.picked = ""
            if (event.button === Qt.RightButton) desk.shell.toggle("desktop", desk.screen, {x: event.x, y: event.y})
        }
    }

    // What the user keeps in the Desktop folder.
    Process {
        id: look
        command: ["sh", "-c", 'd=$(xdg-user-dir DESKTOP); [ "$d" != "$HOME" ] && find "$d" -mindepth 1 -maxdepth 1 ! -name ".*" -printf "%y\\t%p\\n" | sort -k2 | head -n 60']
        stdout: StdioCollector {
            onStreamFinished: desk.files = text.split("\n").filter(l => l).map(l => {
                const [kind, path] = [l[0], l.slice(2)]
                return {name: path.split("/").pop().replace(/\.desktop$/, ""), icon: kind === "d" ? "folder" : path.endsWith(".desktop") ? "application-x-executable" : "text-x-generic",
                        command: path.endsWith(".desktop") ? ["gio", "launch", path] : ["xdg-open", path]}
            })
        }
    }
    Timer { interval: 5000; repeat: true; running: true; triggeredOnStart: true; onTriggered: look.running = true }

    Flow {
        flow: Flow.TopToBottom; spacing: 6
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 10; bottomMargin: 50 }
        Repeater {
            model: [{name: "Computer", icon: "computer", command: ["xdg-open", "/"]}, {name: "Home", icon: "user-home", command: ["xdg-open", desk.shell.home]},
                    {name: "Recycle Bin", icon: "user-trash", command: ["xdg-open", "trash:///"]},
                    {name: "Frost Store", icon: "/usr/share/frost-desktop/icons/store.svg", command: ["frost-store"]}].concat(desk.files)
            Item {
                id: thing
                required property var modelData
                width: 88; height: 92
                Rectangle {
                    anchors.fill: parent; radius: 3; visible: over.containsMouse || desk.picked === thing.modelData.name
                    color: desk.picked === thing.modelData.name ? "#60a8d8ff" : "#30ffffff"; border { width: 1; color: "#80ffffff" }
                }
                IconImage { anchors.horizontalCenter: parent.horizontalCenter; y: 6; implicitSize: 48; source: desk.shell.icon(thing.modelData.icon, "folder") }
                Label {
                    y: 57; width: parent.width - 6; x: 3; height: 32; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignTop
                    wrapMode: Text.Wrap; maximumLineCount: 2; text: thing.modelData.name
                    color: "white"; font.pixelSize: 12; style: Text.Outline; styleColor: "#a0082038"
                }
                MouseArea {
                    id: over
                    anchors.fill: parent; hoverEnabled: true
                    onClicked: desk.picked = thing.modelData.name
                    onDoubleClicked: { desk.picked = ""; desk.shell.run(thing.modelData.command) }
                }
            }
        }
    }

    // A clock gadget, drawn new every second.
    Item {
        visible: desk.width > 900
        anchors { right: parent.right; top: parent.top; margins: 22 }
        width: 132; height: 132
        SystemClock { id: time; precision: SystemClock.Seconds }
        Rectangle { anchors.fill: parent; radius: 66; border { width: 1; color: "#a0102238" } gradient: Gradient { GradientStop { position: 0; color: "#f4fbff" } GradientStop { position: 1; color: "#7fa9d0" } } }
        Rectangle { anchors { fill: parent; margins: 8 } radius: 58; color: "#f9fcff"; border { width: 1; color: "#7089a3" } }
        Repeater {
            model: 12
            Item {
                required property int index
                anchors.fill: parent; rotation: index * 30
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 13; width: parent.index % 3 ? 2 : 3; height: parent.index % 3 ? 5 : 9; color: "#33485e" }
            }
        }
        component Hand: Item {
            property real turn
            property real reach
            property real thick: 3
            property color ink: "#22364b"
            anchors.fill: parent; rotation: turn
            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 - parent.reach; width: parent.thick; height: parent.reach + 8; radius: 1; color: parent.ink; antialiasing: true }
        }
        Hand { turn: (time.hours % 12) * 30 + time.minutes / 2; reach: 29; thick: 5 }
        Hand { turn: time.minutes * 6; reach: 43; thick: 3 }
        Hand { turn: time.seconds * 6; reach: 47; thick: 1.4; ink: "#c43a22" }
        Rectangle { anchors.centerIn: parent; width: 9; height: 9; radius: 5; color: "#22364b" }
    }
}
