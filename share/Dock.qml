import QtQuick
import QtQuick.Window
import QtCore
import org.kde.layershell as Shell

Window {
    id: dock
    visible: !away
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    Shell.Window.anchors: Shell.Window.AnchorBottom
    Shell.Window.layer: Shell.Window.LayerTop
    Shell.Window.scope: "frost-taskbar"
    Shell.Window.exclusionZone: 68
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone
    width: Math.max(320, Math.min(16384, Screen.width) - 24)
    height: 68
    property var tasks: ({windows:[], active:"frost"})
    property var info: ({})
    readonly property bool away: tasks.active !== "frost"
    property string menu: ""
    readonly property string runtime: StandardPaths.writableLocation(StandardPaths.RuntimeLocation)+"/frost/"
    readonly property bool compact: width < 890
    readonly property var apps: ["files","music","weather","notes","calc","terminal","settings"]
    readonly property var names: ["Files","Music","Weather","Notes","Calculator","Terminal","Settings"]
    function launch(key) { menu=""; console.log("launch:"+key) }
    function activate(id) { menu=""; console.log("task:"+id) }
    function keyFor(w) {
        const a = w.app.toLowerCase()
        if(a.includes("konsole")) return "terminal"
        if(a.includes("systemsettings")) return "settings"
        for (const key of apps)
            if(a==="frost-"+key || w.title.toLowerCase().startsWith("frost "+key)) return key
        return "app"
    }
    property string lastTasks: ""
    function read(name) {
        const req = new XMLHttpRequest()
        req.onreadystatechange = function(){
            if(req.readyState !== XMLHttpRequest.DONE || !req.responseText) return
            try {
                const value=JSON.parse(req.responseText)
                if(name==="tasks") {
                    if(dock.lastTasks===req.responseText) return
                    dock.lastTasks=req.responseText
                    dock.tasks=value
                }
                else dock.info=value
            } catch(e) {}
        }
        req.open("GET",runtime+name+".json"); req.send()
    }
    Timer { interval: 450; running:true; repeat:true; triggeredOnStart:true; onTriggered: dock.read("tasks") }
    Timer { interval: 4000; running:true; repeat:true; triggeredOnStart:true; onTriggered: dock.read("status") }

    Background { transientParent: null; visible: dock.tasks.active !== "kde" }
    Island { transientParent: null; visible: !dock.away }
    NotificationCenter { transientParent: null }
    Loader {
        active: !dock.away && dock.menu!==""
        sourceComponent: dock.menu==="apps" ? start : controlPane
        Component {id:start; Start {transientParent:null; bar:dock}}
        Component {id:controlPane; Hub {transientParent:null; bar:dock}}
    }
    Rectangle {
        anchors.fill: parent; anchors.bottomMargin: 10; radius: 19
        border.color: "#40bde1ff"
        gradient: Gradient { GradientStop { position:0; color:"#ed17263c" } GradientStop { position:1; color:"#f5091121" } }
        Row {
            id: pins
            x: 9; anchors.verticalCenter: parent.verticalCenter; spacing: 3
            Rectangle {
                width:44; height:44; radius:14
                color: home.containsMouse || dock.menu==="apps" ? "#304c9eff" : "transparent"
                Image { anchors.centerIn: parent; width:32; height:32; source:"logo.png"; sourceSize.width:72; fillMode:Image.PreserveAspectFit }
                MouseArea { id:home; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                    onClicked: dock.menu=dock.menu==="apps"?"":"apps" }
            }
            Item { width:13; height:44; Rectangle {anchors.centerIn:parent; width:1; height:24; color:"#38b9daff"} }
            Repeater {
                model: dock.width<560 ? 2 : dock.compact ? 5 : 7
                delegate: Rectangle {
                    required property int index
                    readonly property string key: dock.apps[index]
                    readonly property var matches: dock.tasks.windows.filter(w=>dock.keyFor(w)===key)
                    readonly property bool focused: matches.some(w=>w.active)
                    width:44; height:44; radius:12
                    color: pointer.containsMouse ? "#32c0deff" : focused ? "#204998fa" : "transparent"
                    Image {
                        anchors.centerIn: parent; source:"icons/"+parent.key+".svg"
                        width:36; height:36; sourceSize.width:72; scale:pointer.containsMouse?1.13:1
                        Behavior on scale { NumberAnimation { duration:130; easing.type:Easing.OutCubic } }
                    }
                    Rectangle { anchors.horizontalCenter:parent.horizontalCenter; y:43; width:parent.focused?15:5; height:3; radius:2; color:"#80e5ff"; visible:parent.matches.length>0 }
                    MouseArea {
                        id:pointer; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        onClicked: mouse => {
                            const m=parent.matches
                            if(mouse.button===Qt.MiddleButton || !m.length) dock.launch(parent.key)
                            else dock.activate(m[(m.findIndex(w=>w.active)+1)%m.length].id)
                        }
                    }
                }
            }
        }
        Rectangle {
            id: controls; anchors.right:parent.right; anchors.rightMargin:8; anchors.verticalCenter:parent.verticalCenter
            width: status.implicitWidth+26; height:40; radius:13; color: controlMouse.containsMouse || dock.menu==="controls" ? "#24c9e6ff" : "#0affffff"
            Status { id:status; stats: dock.info; compact: dock.compact; anchors.centerIn:parent }
            MouseArea { id:controlMouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                onClicked: dock.menu=dock.menu==="controls"?"":"controls"
                onWheel: wheel=>dock.launch(wheel.angleDelta.y>0?"up":"down") }
        }
        ListView {
            anchors.left:pins.right; anchors.leftMargin:14; anchors.right:controls.left; anchors.rightMargin:12
            anchors.verticalCenter:parent.verticalCenter; height:38; clip:true; orientation:ListView.Horizontal; spacing:6
            model: dock.tasks.windows
            delegate: Rectangle {
                required property var modelData
                height:38; width:Math.max(72, Math.min(175,(ListView.view.width+6)/Math.max(1,ListView.view.count)-6))
                radius:12; color:modelData.active?"#30547d":taskMouse.containsMouse?"#293f59":"#16273d"
                Image {x:9; y:9; width:20; height:20; source:"icons/"+dock.keyFor(parent.modelData)+".svg"}
                Text {x:36; width:parent.width-44; height:38; verticalAlignment:Text.AlignVCenter; text:parent.modelData.title; textFormat:Text.PlainText; elide:Text.ElideRight; color:parent.modelData.minimized?"#8ca5c3":"white"; font.pixelSize:12}
                MouseArea { id:taskMouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:dock.activate(parent.modelData.id) }
            }
        }
    }
}
