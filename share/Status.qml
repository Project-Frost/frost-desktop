// Frost Desktop — bottom-right status pill (wifi / sound / battery / clock).
// Values come from a JSON file that `frost-statusd` keeps fresh.
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtCore
import org.kde.layershell as Shell

Window {
    id: status
    visible: true
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    Shell.Window.anchors: Shell.Window.AnchorBottom | Shell.Window.AnchorRight
    Shell.Window.layer: Shell.Window.LayerTop
    Shell.Window.scope: "frost-status"
    Shell.Window.exclusionZone: 0
    Shell.Window.margins.bottom: 18
    Shell.Window.margins.right: 18
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone

    property string clock: Qt.formatDateTime(new Date(), "ddd d  hh:mm")
    property string wifi:  ""
    property string sound: ""
    property string batt:  "100%"
    property bool   online: true
    property bool   muted:  false
    property bool   charging: false

    width:  pill.implicitWidth + 36
    height: 44

    function refresh() {
        var req = new XMLHttpRequest()
        req.onreadystatechange = function() {
            if (req.readyState !== XMLHttpRequest.DONE) return
            if (req.status !== 200 && req.responseText.length === 0) return
            try {
                var j = JSON.parse(req.responseText)
                status.wifi     = j.wifi     || ""
                status.sound    = (j.sound || 0) + ""
                status.batt     = (j.battery || 0) + "%"
                status.online   = !!j.online
                status.muted    = !!j.muted
                status.charging = !!j.charging
            } catch (e) {}
        }
        // XDG_CACHE_HOME expansion would need a QML env read; fall back to the
        // common path. frost-statusd writes to both locations.
        req.open("GET", StandardPaths.writableLocation(StandardPaths.RuntimeLocation) + "/frost/status.json", true)
        req.send()
    }
    Timer {
        interval: 2000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: {
            status.clock = Qt.formatDateTime(new Date(), "ddd d  hh:mm")
            status.refresh()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#d92a3344"
        border.color: "#30ffffff"
        border.width: 1

        RowLayout {
            id: pill
            anchors.fill: parent
            anchors.leftMargin: 18; anchors.rightMargin: 18
            spacing: 14

            Text { text: status.online ? "\u25C9" : "\u25CB"; color: "#eaf4ff"; font.pixelSize: 15 }
            Text { text: status.muted ? "\u{1F507}" : "\u{1F50A}"; color: "#eaf4ff"; font.pixelSize: 15 }
            Text {
                text: (status.charging ? "\u26A1 " : "\u{1F50B} ") + status.batt
                color: "#eaf4ff"; font.pixelSize: 13
            }
            Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 18; color: "#30ffffff" }
            Text { text: status.clock; color: "#eaf4ff"; font.pixelSize: 13; font.bold: true }
        }
    }
}
