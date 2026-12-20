import QtQuick

Row {
    id: status
    required property var stats
    required property bool compact
    spacing: 12
    property string now: Qt.formatDateTime(new Date(), compact ? "hh:mm" : "ddd  d MMM   hh:mm")
    Timer { interval: 2000; running: true; repeat: true; onTriggered: status.now = Qt.formatDateTime(new Date(), status.compact ? "hh:mm" : "ddd  d MMM   hh:mm") }
    Canvas {
        width: 20; height: 22; visible: !status.compact
        property bool online: !!status.stats.network
        onOnlineChanged: requestPaint()
        onPaint: {
            let c=getContext("2d"); c.reset(); c.strokeStyle=online?"#edf7ff":"#8a9db7"; c.lineCap="round"; c.lineWidth=1.8
            for(let r of [2,6,10]) { c.beginPath(); c.arc(10,16,r,-2.36,-.78); c.stroke() }
            if(!online) {c.beginPath(); c.moveTo(3,3); c.lineTo(17,18); c.stroke()}
        }
    }
    Canvas {
        width: 21; height: 22; visible: !status.compact
        property bool silent: !!status.stats.muted || !status.stats.sound
        onSilentChanged: requestPaint()
        onPaint: {
            let c=getContext("2d"); c.reset(); c.fillStyle=c.strokeStyle="#edf7ff"; c.lineWidth=1.6; c.lineCap="round"
            c.beginPath(); c.moveTo(1,8); c.lineTo(5,8); c.lineTo(10,4); c.lineTo(10,18); c.lineTo(5,14); c.lineTo(1,14); c.fill()
            if(silent) {c.beginPath(); c.moveTo(14,9); c.lineTo(19,14); c.moveTo(14,14); c.lineTo(19,9); c.stroke()}
            else for(let r of [5,8]) {c.beginPath(); c.arc(10,11,r,-.8,.8); c.stroke()}
        }
    }
    Text { visible: !status.compact && status.stats.battery != null; text: (status.stats.battery || 0)+"%"; color: "#eaf6ff"; font.pixelSize: 13; lineHeightMode: Text.FixedHeight; lineHeight: 22 }
    Text { text: status.now; color: "#f6f9ff"; font.pixelSize: 13; font.weight: Font.DemiBold; height:22; verticalAlignment: Text.AlignVCenter }
}
