import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.layershell as Shell

Window {
    id:panel
    required property var bar
    readonly property var theme:bar.theme
    readonly property int current:bar.tasks.workspace || 1
    readonly property int group:current>5 ? 5 : 0
    readonly property bool spaces:bar.nativeHypr && width>=340
    color:"transparent"
    flags:Qt.FramelessWindowHint
    Shell.Window.anchors:Shell.Window.AnchorTop
    Shell.Window.layer:Shell.Window.LayerTop
    Shell.Window.scope:"frost-panel"
    Shell.Window.exclusionZone:58
    Shell.Window.keyboardInteractivity:badge.expanded ? Shell.Window.KeyboardInteractivityExclusive : Shell.Window.KeyboardInteractivityNone
    width:Math.max(300,Math.min(16384,Screen.width)-32)
    height:badge.expanded ? Screen.height-bar.height : 59
    MouseArea {
        id:dismiss
        anchors.fill:parent; enabled:badge.expanded; acceptedButtons:Qt.AllButtons
        onClicked:mouse=>{
            if(!badge.contains(badge.mapFromItem(dismiss,mouse.x,mouse.y))) panel.bar.menu=""
        }
    }
    Island {
        id:badge
        bar:panel.bar
        anchors.horizontalCenter:parent.horizontalCenter
        visible:Screen.width>=790
    }
    Surface {
        id:workspaces
        anchors.left:parent.left; y:12; height:40; width:row.width+12
        fill:panel.theme.glass; edge:panel.theme.edge
        WheelHandler {
            onWheel: event=>{
                if(panel.spaces) panel.bar.workspace(Math.max(1,Math.min(10,panel.current+(event.angleDelta.y<0?1:-1))))
            }
        }
        Row {
            id:row
            anchors.centerIn:parent; spacing:3; height:30
            Rectangle {
                height:30; width:30; radius:15
                color:overview.containsMouse || panel.bar.menu==="overview" ? panel.theme.accent : "transparent"
                Glyph {
                    anchors.centerIn:parent; name:"grid"; width:17; height:17
                    ink:overview.containsMouse || panel.bar.menu==="overview" ? panel.theme.deep : panel.theme.accent
                }
                Controls.ToolTip.visible:overview.containsMouse && panel.bar.menu===""
                Controls.ToolTip.delay:420; Controls.ToolTip.text:"Windows    Super + Tab"
                MouseArea {
                    id:overview; anchors.fill:parent; cursorShape:Qt.PointingHandCursor; hoverEnabled:true
                    onClicked:panel.bar.openMenu("overview")
                }
            }
            Item {
                visible:panel.spaces; width:9; height:30
                Rectangle {anchors.centerIn:parent; color:panel.theme.edge; width:1; height:16}
            }
            Repeater {
                model:panel.spaces ? 5 : 0
                Rectangle {
                    id:ws
                    required property int index
                    readonly property int number:panel.group+index+1
                    readonly property bool selected:panel.current===number
                    readonly property bool occupied:panel.bar.tasks.windows.some(w=>w.workspace===number)
                    width:selected ? 39 : 27; height:30; radius:15
                    color:selected ? panel.theme.accent : select.containsMouse ? "#3effffff":"transparent"
                    Behavior on width {NumberAnimation{duration:170; easing.type:Easing.OutCubic}}
                    Behavior on color {ColorAnimation{duration:140}}
                    Text {
                        anchors.centerIn:parent; anchors.verticalCenterOffset:!ws.selected && ws.occupied ? -2 : 0
                        text:ws.number; color:ws.selected ? panel.theme.deep : ws.occupied ? "white" : "#cfc8dd"
                        font {family:panel.theme.font; weight:Font.DemiBold; pixelSize:13}
                    }
                    Rectangle {
                        visible:ws.occupied && !ws.selected
                        width:4; height:4; radius:2; color:panel.theme.warm
                        anchors.horizontalCenter:parent.horizontalCenter; y:24
                    }
                    Accessible.name:"Workspace "+number
                    MouseArea {
                        id:select; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        onClicked:panel.bar.workspace(ws.number)
                    }
                }
            }
        }
    }
    Surface {
        id:controls
        anchors.right:parent.right; y:12; height:40; width:status.width+32
        fill:controlMouse.containsMouse || panel.bar.menu==="controls" ? Qt.lighter(panel.theme.glass,1.52) : panel.theme.glass
        edge:panel.theme.edge
        Status {
            id:status; theme:panel.theme; stats:panel.bar.info
            small:panel.width<870; narrow:panel.width<488; anchors.centerIn:parent
        }
        MouseArea {
            id:controlMouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
            onClicked:panel.bar.openMenu("controls")
            onWheel:wheel=>console.log("launch:"+(wheel.angleDelta.y>0?"up":"down"))
        }
    }
}
