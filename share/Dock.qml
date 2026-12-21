import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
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
    Shell.Window.exclusionZone: height
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone
    width: Math.max(300,Math.min(16384,Screen.width)-32)
    height: small ? 68 : 82
    readonly property bool small: width < 820 || Screen.height < 630
    readonly property bool narrow: width < 620
    property alias theme: skin
    Theme { id: skin }
    property var tasks: ({windows:[], active:"frost"})
    property var info: ({})
    readonly property bool away: tasks.active !== "frost"
    property string menu: ""
    readonly property string runtime: StandardPaths.writableLocation(StandardPaths.RuntimeLocation)+"/frost/"
    readonly property var apps: ["files","music","weather","notes","calc","game","terminal","settings"]
    readonly property var names: ["Files","Music","Weather","Notes","Calculator","Game Mode","Terminal","Settings"]
    readonly property int available: Math.max(60,width-26)
    readonly property int launcherWidth: pitch+18
    readonly property int pitch: small ? 44 : 54
    readonly property int capacity: Math.max(1,Math.floor((available-launcherWidth)/pitch))
    readonly property var pins: apps.slice(0,Math.min(capacity,apps.length))
    readonly property var extra: tasks.windows.filter(w=>!pins.includes(keyFor(w)))
    readonly property int islandHeight: small ? 50 : 62
    readonly property bool nativeHypr:tasks.compositor==="hyprland"
    property double lastRequest:0
    function openMenu(name) { menu=menu===name ? "" : name }
    function workspace(n) { menu=""; console.log("workspace:"+n) }
    function launch(key) { menu=""; console.log("launch:"+key) }
    function activate(id) { menu=""; console.log("task:"+id) }
    function keyFor(w) {
        const a = w.app.toLowerCase()
        if(a==="kitty") return "kitty"
        if(a.includes("konsole") || a==="foot" || a==="frost-terminal") return "terminal"
        if(a.includes("systemsettings")) return "settings"
        if(w.title.toLowerCase().startsWith("frost game")) return "game"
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
                if(name==="tasks") {
                    if(dock.lastTasks===req.responseText) return
                    dock.tasks=JSON.parse(req.responseText)
                    dock.lastTasks=req.responseText
                    if(dock.away) dock.menu=""
                    const action=dock.tasks.request
                    if(action && action.time>dock.lastRequest && Date.now()-action.time<2400) {
                        dock.lastRequest=action.time
                        dock.openMenu(action.menu)
                    }
                } else dock.info=JSON.parse(req.responseText)
            } catch(e) {}
        }
        req.open("GET",runtime+name+".json"); req.send()
    }
    Timer { interval: 220; running:true; repeat:true; triggeredOnStart:true; onTriggered: dock.read("tasks") }
    Timer { interval: 4000; running:!dock.away; repeat:true; triggeredOnStart:true; onTriggered: dock.read("status") }

    Background { transientParent:null; visible:dock.nativeHypr || dock.tasks.active!=="kde"; theme:skin; showClock:!dock.away }
    Panel { transientParent:null; visible:!dock.away; bar:dock }
    NotificationCenter { transientParent:null; theme:skin }
    Loader {
        active: !dock.away && ["apps","overview","controls"].includes(dock.menu)
        sourceComponent: Flyout { transientParent:null; bar:dock }
    }
    Surface {
        id: center
        y:5; height:dock.islandHeight; anchors.horizontalCenter:parent.horizontalCenter
        width:Math.min(dock.available,appsRow.width)+20
        fill: skin.glass; edge:skin.edge
        Behavior on width {NumberAnimation{duration:160; easing.type:Easing.OutCubic}}
        Flickable {
            id: strip
            x:10; width:parent.width-20; height:parent.height
            boundsBehavior:Flickable.StopAtBounds
            clip:true; contentWidth:appsRow.width; contentHeight:height
            // The row may finish measuring before its pill reaches full width.
            onWidthChanged: contentX=Math.max(0,contentWidth-width)
            onContentWidthChanged: if(width>0) contentX=Math.max(0,contentWidth-width)
            WheelHandler {
                onWheel:event=>{
                    if (strip.contentWidth>strip.width)
                        strip.contentX=Math.max(0, Math.min(strip.contentWidth-strip.width,
                            strip.contentX-(event.angleDelta.y+event.angleDelta.x)*dock.pitch/120))
                }
            }
            Row {
                id:appsRow; height:parent.height
                Item {
                    width:dock.launcherWidth; height:dock.islandHeight
                    Rectangle {
                        x:5; anchors.verticalCenter:parent.verticalCenter; width:dock.pitch-10; height:width; radius:width/2
                        color:homeMouse.containsMouse || dock.menu==="apps" ? skin.accent : "#faf7ff"
                        Image {
                            anchors.centerIn:parent; width:parent.width*.80; height:width
                            source:"logo.png"; sourceSize.width:92; fillMode:Image.PreserveAspectFit
                            rotation:dock.menu==="apps" ? 30 : 0
                            Behavior on rotation {NumberAnimation{duration:225; easing.type:Easing.OutCubic}}
                        }
                    }
                    Rectangle {x:parent.width-10; anchors.verticalCenter:parent.verticalCenter; width:1; height:parent.height*.47; color:skin.edge}
                    Controls.ToolTip.visible:homeMouse.containsMouse && dock.menu!=="apps"
                    Controls.ToolTip.delay:420
                    Controls.ToolTip.text:"Apps    Super + Space"
                    MouseArea {
                        id:homeMouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        onClicked:dock.openMenu("apps")
                    }
                }
                Repeater {
                    model:dock.pins
                    AppButton {
                        required property string modelData
                        required property int index
                        key:modelData; title:dock.names[index]
                        matches:dock.tasks.windows.filter(w=>dock.keyFor(w)===key)
                    }
                }
                Item {
                    width:12; height:parent.height; visible:dock.extra.length>0
                    Rectangle { anchors.centerIn:parent; height:parent.height*.48; width:1; color:skin.edge }
                }
                Repeater {
                    model:dock.extra
                    AppButton {
                        required property var modelData
                        key:dock.keyFor(modelData); title:modelData.title
                        matches:[modelData]
                    }
                }
            }
        }
    }
    component AppButton: Item {
        id: app
        required property string key
        required property string title
        required property var matches
        readonly property bool focused: matches.some(w=>w.active)
        width:dock.pitch; height:dock.islandHeight
        Controls.ToolTip.visible: pointer.containsMouse
        Controls.ToolTip.delay: 440
        Controls.ToolTip.text: title
        Image {
            anchors.centerIn:parent; anchors.verticalCenterOffset:pointer.containsMouse ? -2 : 0
            source:"icons/"+app.key+".svg"
            width:dock.pitch-10; height:width; sourceSize.width:96
            scale:pointer.pressed ? .93 : pointer.containsMouse ? 1.10 : 1
            Behavior on scale { NumberAnimation { duration:145; easing.type:Easing.OutCubic } }
            Behavior on anchors.verticalCenterOffset {NumberAnimation{duration:145}}
        }
        Rectangle {
            anchors { horizontalCenter:parent.horizontalCenter; bottom:parent.bottom; bottomMargin:dock.small?3:4 }
            width:app.focused ? 17 : 5; height:3; radius:2; color:skin.accent; visible:app.matches.length>0
            Behavior on width { NumberAnimation { duration:160 } }
        }
        MouseArea {
            id:pointer; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onClicked:mouse=>{
                const m=app.matches
                if(!m.length || (mouse.button===Qt.MiddleButton && app.key!=="app")) dock.launch(app.key)
                else dock.activate(m[(m.findIndex(w=>w.active)+1)%m.length].id)
            }
        }
    }
}
