// Notifications, as balloons above the clock.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: area
    required property var shell
    required property var notes
    anchors { right: true; bottom: true }
    margins { right: 10; bottom: 6 }
    implicitWidth: 330
    implicitHeight: Math.max(1, stack.height)
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    visible: notes.values.length > 0
    color: "transparent"
    WlrLayershell.namespace: "frost-retro-balloons"
    WlrLayershell.layer: WlrLayer.Overlay
    Column {
        id: stack
        width: parent.width; spacing: 6
        Repeater {
            model: area.notes
            Rectangle {
                id: balloon
                required property var modelData
                width: stack.width; height: words.height + 24
                radius: 7; border { width: 1; color: "#767f89" }
                gradient: Gradient { GradientStop { position: 0; color: "#ffffff" } GradientStop { position: 1; color: "#e4eaf4" } }
                Timer { running: true; interval: balloon.modelData.expireTimeout > 0 ? Math.min(60000, balloon.modelData.expireTimeout) : 7000; onTriggered: balloon.modelData.expire() }
                MouseArea { anchors.fill: parent; onClicked: balloon.modelData.dismiss() }
                IconImage { x: 12; y: 12; implicitSize: 32; source: balloon.modelData.image || area.shell.icon(balloon.modelData.appIcon, "dialog-information") }
                Column {
                    id: words
                    x: 54; y: 12; width: parent.width - 84; spacing: 5
                    Label { width: parent.width; text: balloon.modelData.summary; color: "#003399"; font.pixelSize: 14; wrapMode: Text.Wrap; maximumLineCount: 2 }
                    Label { width: parent.width; visible: !!text; text: balloon.modelData.body.replace(/<[^>]*>/g, ""); wrapMode: Text.Wrap; maximumLineCount: 5; font.pixelSize: 12 }
                    Row {
                        spacing: 12
                        Repeater {
                            model: balloon.modelData.actions
                            Label {
                                required property var modelData
                                text: modelData.text; color: "#0066cc"; font { pixelSize: 12; underline: act.containsMouse }
                                MouseArea { id: act; anchors.fill: parent; hoverEnabled: true; onClicked: parent.modelData.invoke() }
                            }
                        }
                    }
                }
                Label { anchors { right: parent.right; top: parent.top; margins: 9 } text: "✕"; color: "#8a94a0"; font.pixelSize: 11 }
            }
        }
    }
}
