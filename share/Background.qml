import QtQuick
import QtQuick.Window
import org.kde.layershell as Shell

// Stay behind Plasma. Its normal desktop takes over once the activity loads.
Window {
    visible: true
    color: "#05192e"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    Shell.Window.anchors: Shell.Window.AnchorTop | Shell.Window.AnchorBottom | Shell.Window.AnchorLeft | Shell.Window.AnchorRight
    Shell.Window.layer: Shell.Window.LayerBackground
    Shell.Window.scope: "frost-background"
    Shell.Window.exclusionZone: -1
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone
    width: Math.max(1, Math.min(16384, Screen.width))
    height: Math.max(1, Math.min(16384, Screen.height))
    Image {
        anchors.fill: parent
        sourceSize.width: Math.min(1600, Screen.width * Screen.devicePixelRatio)
        source: "Dawn.svg"
        cache: false
        fillMode: Image.PreserveAspectCrop
    }
    Column {
        x: parent.width * .095
        y: parent.height * .115
        spacing: 14
        visible: parent.height > 420
        property date now: new Date()
        id: glance
        Timer { interval: 15000; running: glance.visible; repeat: true; onTriggered: glance.now = new Date() }
        Item {
            width: Math.min(232, glance.parent.height * .28, glance.parent.width * .24)
            height: width
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    c.fillStyle = "#f4ebff"
                    c.beginPath()
                    for (let i=0; i<=360; ++i) {
                        const t=i*Math.PI/180, r=width*(.474+.023*Math.cos(12*t))
                        c.lineTo(width/2+r*Math.sin(t),height/2-r*Math.cos(t))
                    }
                    c.fill()
                }
            }
            Repeater {
                model: 12
                Rectangle {
                    required property int index
                    width: parent.width*(index%3===0 ? .045 : .022); height:width; radius:width/2
                    color:index===0?"#ed785e":"#9881c6"
                    x: parent.width*(.5+.382*Math.sin(index*Math.PI/6))-width/2
                    y: parent.height*(.5-.382*Math.cos(index*Math.PI/6))-height/2
                }
            }
            component Hand: Rectangle {
                x:(parent.width-width)/2; y:parent.height/2-height
                transformOrigin:Item.Bottom; radius:width/2
            }
            Hand {width:parent.width*.078; height:parent.height*.26; color:"#36265f"; rotation:glance.now.getHours()*30+glance.now.getMinutes()/2}
            Hand {width:parent.width*.046; height:parent.height*.35; color:"#8461cd"; rotation:glance.now.getMinutes()*6}
            Rectangle {anchors.centerIn:parent;width:parent.width*.088;height:width;radius:width/2;color:"#ff967c"}
        }
        Rectangle {
            anchors.horizontalCenter:parent.horizontalCenter
            width:dateLabel.implicitWidth+34; height:39; radius:20; color:"#302652"
            Text { id:dateLabel; anchors.centerIn:parent; color:"#f9f1ff"; font.pixelSize:15; font.weight:Font.DemiBold
                text:Qt.formatDate(glance.now,"ddd, d MMMM") }
        }
    }
}
