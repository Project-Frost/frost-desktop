// Frost Desktop — bottom-centre app dock, LunariaOS-styled pill.
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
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

    // Each entry: icon name (freedesktop) or absolute path, and the desktop
    // file to hand off to KIO. "sep" draws a thin divider.
    readonly property var items: [
        { kind: "logo",   icon: "/usr/share/frost-desktop/logo.png", entry: "" },
        { kind: "sep",    icon: "",                                  entry: "" },
        { kind: "app",    icon: "system-file-manager",               entry: "frost-files.desktop" },
        { kind: "app",    icon: "audio-x-generic",                   entry: "frost-music.desktop" },
        { kind: "app",    icon: "accessories-calculator",            entry: "frost-calc.desktop" },
        { kind: "app",    icon: "image-x-generic",                   entry: "org.kde.gwenview.desktop" },
        { kind: "app",    icon: "preferences-system",                entry: "systemsettings.desktop" }
    ]

    readonly property int cell: 54
    readonly property int pad:  12
    width:  pad*2 + items.length*cell + 8*(items.length - 1)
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

                        Image {
                            anchors.centerIn: parent
                            width: 36; height: 36
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            source: modelData.kind === "logo"
                                ? "file://" + modelData.icon
                                : ("image://icon/" + modelData.icon)
                        }
                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            // KIO resolves the applications: scheme in Plasma; the
                            // session falls back to xdg-open via desktop-file-utils.
                            onClicked: if (modelData.entry !== "") Qt.openUrlExternally("applications:" + modelData.entry)
                        }
                    }
                }
            }
        }
    }
}
