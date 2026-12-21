import QtQuick

Row {
    id: status
    required property var stats
    required property var theme
    required property bool small
    required property bool narrow
    spacing: small ? 8 : 12
    Glyph {
        name: status.stats.network ? "wifi" : "offline"
        visible:!status.narrow
        opacity:status.stats.network ? 1 : .65
    }
    Glyph {
        name: status.stats.muted || !status.stats.sound ? "mute" : "sound"
        visible:!status.small
    }
    Rectangle {
        visible:!status.small && status.stats.battery!=null; width:37; height:22; radius:11
        color:status.stats.charging ? status.theme.cool : status.theme.accent
        Text {
            anchors.centerIn:parent; text:(status.stats.battery || 0)+"%"
            font.pixelSize:11; font.weight:Font.Bold; color:status.theme.deep
        }
    }
    Rectangle { width:1; height:22; color:status.theme.edge; visible:!status.small }
    Text {
        text: Qt.formatTime(status.theme.now,"hh:mm"); color:"#faf7ff"
        font { pixelSize:15; family:status.theme.font; weight:Font.DemiBold }
        height:22; verticalAlignment:Text.AlignVCenter
    }
}
