// Frost Desktop — stacked notification toasts above the status pill.
// Fed by `frost-notify <title> <body> [icon]`, which appends a JSON record
// to /run/user/UID/frost/notifications.ndjson. The window polls the last few
// lines and renders them as rounded cards.
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtCore
import org.kde.kirigami as Kirigami
import org.kde.layershell as Shell

Window {
    id: nc
    visible: toasts.count > 0
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    Shell.Window.anchors: Shell.Window.AnchorBottom | Shell.Window.AnchorRight
    Shell.Window.layer: Shell.Window.LayerTop
    Shell.Window.scope: "frost-notifications"
    Shell.Window.exclusionZone: 0
    Shell.Window.margins.bottom: 74   // sits just above the Status pill
    Shell.Window.margins.right: 18
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone

    width: 410
    height: 320

    ListModel { id: toasts }
    property string lastText: ""
    Timer { id: expiry; interval: 8000; onTriggered: toasts.clear() }

    function tail() {
        var req = new XMLHttpRequest()
        req.onreadystatechange = function() {
            if (req.readyState !== XMLHttpRequest.DONE) return
            var text = req.responseText || ""
            var lines = text.split(/\r?\n/).filter(function(l){return l.length})
            if (text === nc.lastText) return
            nc.lastText = text
            expiry.restart()
            var start = Math.max(0, lines.length - 4)
            toasts.clear()
            for (var i = start; i < lines.length; i++) {
                try { toasts.append(JSON.parse(lines[i])) } catch (e) {}
            }
        }
        req.open("GET", StandardPaths.writableLocation(StandardPaths.RuntimeLocation) + "/frost/notifications.ndjson", true)
        req.send()
    }
    Timer { interval: 1500; repeat: true; running: true; triggeredOnStart: true; onTriggered: nc.tail() }

    ColumnLayout {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        spacing: 10

        Repeater {
            model: toasts
            delegate: Rectangle {
                required property var model
                Layout.preferredWidth: 410
                Layout.preferredHeight: body.implicitHeight + 46
                radius: 18
                color: "#e62a3344"
                border.color: "#30ffffff"
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 42; Layout.preferredHeight: 42
                        radius: 21; color: "#20ffffff"
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: 26; height: 26
                            source: (model.icon || "dialog-information")
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        RowLayout {
                            Layout.fillWidth: true
                            Text { Layout.fillWidth: true; text: model.title || ""
                                   color: "#eaf4ff"; font.pixelSize: 14; font.bold: true; elide: Text.ElideRight }
                            Text { text: model.ts || ""; color: "#9fb5d6"; font.pixelSize: 12 }
                        }
                        Text { id: body; Layout.fillWidth: true; text: model.body || ""
                               color: "#cfe0f6"; font.pixelSize: 13; wrapMode: Text.WordWrap }
                    }
                }
            }
        }
    }
}
