import QtQuick
import QtQuick.Window
import org.kde.layershell as Shell
import org.kde.plasma.private.mpris as Media

Window {
    id: island
    visible: true
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    Shell.Window.anchors: Shell.Window.AnchorTop
    Shell.Window.layer: Shell.Window.LayerTop
    Shell.Window.scope: "frost-island"
    Shell.Window.exclusionZone: 0
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone
    property bool expanded: false
    property string clock: Qt.formatTime(new Date(), "hh:mm")
    Media.Mpris2Model { id: sources }
    readonly property var player: sources.currentPlayer
    width: expanded ? 340 : (player ? 250 : 184)
    height: expanded ? 119 : 52
    Timer { interval: 3000; repeat: true; running: true; onTriggered: island.clock = Qt.formatTime(new Date(), "hh:mm") }
    Timer { id: closeTimer; interval: 9000; onTriggered: island.expanded = false }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 8
        color: "#f30a1325"; radius: 19; border.color: "#557399"
        Row {
            x: 13; y: 7; spacing: 9
            Image { source: island.player && island.player.artUrl ? island.player.artUrl : "logo.png"; sourceSize.width: 64; width: 22; height: 22; fillMode: Image.PreserveAspectFit }
            Text {
                text: island.player ? (island.player.track || island.player.identity) : "Frost   " + island.clock
                color: "white"; font.pixelSize: 13; font.bold: true; height: 22
                verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; width: island.width - 74
            }
        }
        MouseArea { width: parent.width; height: 36; cursorShape: Qt.PointingHandCursor
            onClicked: { island.expanded = !island.expanded; closeTimer.restart() }
        }
        Column {
            visible: island.expanded; y: 40; anchors.horizontalCenter: parent.horizontalCenter; spacing: 8
            Text { text: island.player ? island.player.artist : Qt.formatDate(new Date(), "dddd, d MMMM")
                width: 295; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: "#b1cff9" }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter; spacing: 18; visible: !!island.player
                Repeater {
                    model: ["◀◀", "▶ Ⅱ", "▶▶"]
                    delegate: Rectangle {
                        required property string modelData
                        required property int index
                        width: 58; height: 29; radius: 14; color: "#25354e"
                        Text { anchors.centerIn: parent; text: modelData; color: "white" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!island.player) return
                                if (index === 0) island.player.Previous()
                                if (index === 1) island.player.PlayPause()
                                if (index === 2) island.player.Next()
                                closeTimer.restart()
                            }
                        }
                    }
                }
            }
            Text { visible: !island.player; text: "No media playing"; color: "#a8b5cc"; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }
}
