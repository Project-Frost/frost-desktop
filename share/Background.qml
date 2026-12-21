import QtQuick
import QtQuick.Window
import org.kde.layershell as Shell

Window {
    id: wall
    required property var theme
    property bool showClock:true
    color: theme.deep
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
        sourceSize.width: Math.min(1920,Screen.width * Screen.devicePixelRatio)
        source: wall.theme.scene.file
        cache: false
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {
        anchors.fill:parent
        color: "#150d25"
        opacity: wall.theme.night ? .28 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }
    }
    Loader {
        x: wall.width*.085
        y: Math.max(65,wall.height*.125)
        width: Math.min(227, wall.height*.285, wall.width*.23)
        height: width
        active: wall.showClock && wall.height>=420 && wall.theme.preferences.clock!=="Off"
        sourceComponent: wall.theme.preferences.clock==="Digital" ? digital : analog
    }
    Component {
        id: digital
        Column {
            spacing: -6
            Repeater {
                model: ["hh","mm"]
                Text {
                    required property string modelData
                    text: Qt.formatTime(wall.theme.now,modelData)
                    font { family:wall.theme.font; weight:Font.Bold; pixelSize:parent.width*.65; letterSpacing:-parent.width*.048 }
                    lineHeightMode: Text.FixedHeight
                    lineHeight: parent.width*.56
                    color: modelData==="hh" ? "#fffbff" : wall.theme.warm
                    style:Text.Raised
                    styleColor:"#4021102c"
                }
            }
        }
    }
    Component {
        id: analog
        Item {
            id: face
            readonly property date now: wall.theme.now
            readonly property color ink: wall.theme.ink
            readonly property color accent: wall.theme.primary
            readonly property color dial: wall.theme.surface
            readonly property color pin: wall.theme.night ? wall.theme.warm : "#ea7550"
            Canvas {
                anchors.fill: parent
                property color fill: face.dial
                onFillChanged:requestPaint()
                onPaint: {
                    const c=getContext("2d")
                    c.reset()
                    c.beginPath()
                    for (let i=0; i<=360; ++i) {
                        const t=i*Math.PI/180, r=width*(.464+.025*Math.cos(12*t))
                        c.lineTo(width/2+r*Math.sin(t),height/2-r*Math.cos(t))
                    }
                    c.fillStyle="#26201932"
                    c.translate(0,width*.02)
                    c.fill()
                    c.translate(0,-width*.02)
                    c.fillStyle=fill
                    c.fill()
                }
            }
            Repeater {
                model: 12
                Rectangle {
                    required property int index
                    width: parent.width*(index%3===0 ? .045 : .022)
                    height: width; radius: width/2
                    color: index===0 ? face.pin : face.accent
                    opacity: index%3===0 ? 1 : .53
                    x: parent.width*(.5+.385*Math.sin(index*Math.PI/6))-width/2
                    y: parent.height*(.5-.385*Math.cos(index*Math.PI/6))-height/2
                }
            }
            component Hand: Rectangle {
                id: hand
                x:(parent.width-width)/2
                y:parent.height/2-height+width/2
                transformOrigin:Item.Center
                radius:width/2
                property real angle
                transform: Rotation {
                    origin.x: hand.width/2; origin.y:hand.height-hand.width/2
                    angle:hand.angle
                }
            }
            Hand {
                width:parent.width*.081; height:parent.height*.30; color:face.ink
                angle:face.now.getHours()*30+face.now.getMinutes()/2
            }
            Hand {
                width:parent.width*.05; height:parent.height*.375; color:face.accent
                angle:face.now.getMinutes()*6
            }
            Rectangle {
                anchors.centerIn:parent; width:parent.width*.09; height:width; radius:width/2
                color:face.pin
            }
        }
    }
}
