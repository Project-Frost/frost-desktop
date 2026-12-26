// Notifications, in the corner under the bar.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

PanelWindow {
    id: area
    required property var shell
    required property var notes
    screen: shell.screen
    anchors { right: true; top: true }
    margins { right: 10; top: 10 }
    implicitWidth: 380
    implicitHeight: Math.max(1, stack.height)
    exclusionMode: ExclusionMode.Normal; exclusiveZone: 0
    visible: notes.values.length > 0
    color: "transparent"
    WlrLayershell.namespace: "frost-zero-toast"
    WlrLayershell.layer: WlrLayer.Overlay
    Column {
        id: stack
        width: parent.width; spacing: 8
        Repeater {
            model: area.notes
            Rectangle {
                id: toast
                required property var modelData
                readonly property var theme: area.shell.theme
                readonly property bool urgent: modelData.urgency === NotificationUrgency.Critical
                readonly property string picture: modelData.image || (modelData.appIcon ? Quickshell.iconPath(modelData.appIcon, true) : "")
                width: stack.width; height: Math.max(words.height, picture ? 48 : 0) + 24
                radius: area.shell.corner
                color: area.shell.tint(theme.bg, .95); border { width: 2; color: urgent ? theme.red : theme.accent }
                Timer {
                    running: !toast.urgent && !hover.containsMouse
                    interval: toast.modelData.expireTimeout > 0 ? Math.min(60000, toast.modelData.expireTimeout) : 6000
                    onTriggered: toast.modelData.expire()
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: event => {
                        const first = toast.modelData.actions[0]
                        if (event.button === Qt.LeftButton && first) first.invoke()
                        else toast.modelData.dismiss()
                    }
                }
                Image { id: art; visible: !!toast.picture; x: 14; y: 12; width: 48; height: 48; source: toast.picture; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(96, 96) }
                Column {
                    id: words
                    x: toast.picture ? 74 : 14; y: 12; width: parent.width - x - 14; spacing: 4
                    Words { shell: area.shell; width: parent.width; text: toast.modelData.summary; font { bold: true; pixelSize: 13 } wrapMode: Text.Wrap; maximumLineCount: 2; color: toast.urgent ? toast.theme.red : toast.theme.accent }
                    Words { shell: area.shell; width: parent.width; visible: !!text; text: toast.modelData.body.replace(/<[^>]*>/g, ""); wrapMode: Text.Wrap; maximumLineCount: 6 }
                    Row {
                        spacing: 14; visible: toast.modelData.actions.length > 0
                        Repeater {
                            model: toast.modelData.actions
                            Words {
                                required property var modelData
                                shell: area.shell; text: "[" + modelData.text + "]"; color: toast.theme.accent2
                                MouseArea { anchors.fill: parent; onClicked: parent.modelData.invoke() }
                            }
                        }
                    }
                }
            }
        }
    }
}
