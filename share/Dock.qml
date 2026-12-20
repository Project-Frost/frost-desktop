// Frost Desktop — bottom-centre app dock, LunariaOS-styled pill.
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.layershell as Shell

Window {
    id: dock
    visible: true
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    Shell.Window.anchors: Shell.Window.AnchorBottom
    Shell.Window.layer: Shell.Window.LayerTop
    Shell.Window.scope: "frost-dock"
    Shell.Window.exclusionZone: 0
    Shell.Window.margins.bottom: 18
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone

    readonly property var items: [
        { kind: "logo", icon: "logo.png", entry: "launcher" },
        { kind: "sep", icon: "", entry: "" },
        { icon: "system-file-manager", entry: "files" },
        { icon: "audio-x-generic", entry: "music" },
        { icon: "weather-clear", entry: "weather" },
        { icon: "accessories-text-editor", entry: "notes" },
        { icon: "accessories-calculator", entry: "calc" },
        { icon: "utilities-terminal", entry: "terminal" },
        { icon: "preferences-system", entry: "settings" }
    ]
    readonly property int cell: Math.max(26, Math.min(50, (Screen.width - 580) / 8))
    readonly property int pad: 10
    width: pad*2 + (items.length - 1)*(cell + 8) + 2
    height: cell + pad*2

    Rectangle {
        anchors.fill: parent
        radius: 30
        color: "#d92a3344"
        border.color: "#30ffffff"
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: dock.pad
            spacing: 8

            Repeater {
                model: dock.items
                delegate: Item {
                    required property var modelData
                    Layout.preferredWidth:  modelData.kind === "sep" ? 2 : dock.cell
                    Layout.preferredHeight: dock.cell

                    Rectangle {
                        visible: modelData.kind === "sep"
                        anchors.centerIn: parent
                        width: 2; height: parent.height - 18
                        radius: 1; color: "#30ffffff"
                    }

                    Rectangle {
                        visible: modelData.kind !== "sep"
                        anchors.fill: parent
                        radius: 14
                        color: hover.containsMouse ? "#22ffffff" : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: dock.cell * 0.76; height: width
                            source: modelData.kind === "logo" ? Qt.resolvedUrl("logo.png") : modelData.icon
                        }
                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: console.log("launch:" + modelData.entry)
                        }
                    }
                }
            }
        }
    }
}
