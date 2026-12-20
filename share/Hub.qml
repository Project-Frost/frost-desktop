import QtQuick
import QtQuick.Window
import org.kde.layershell as Shell

Window {
    id: hub
    required property var bar
    readonly property bool apps: bar.menu==="apps"
    visible: bar.menu!=="" && !bar.away
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    color:"transparent"
    width: Math.min(388, Screen.width-24)
    height: Math.min(apps?368:364,Screen.height-80)
    Shell.Window.anchors: Shell.Window.AnchorBottom | (apps ? Shell.Window.AnchorLeft : Shell.Window.AnchorRight)
    Shell.Window.layer: Shell.Window.LayerTop
    Shell.Window.scope: "frost-hub"
    Shell.Window.margins.left: 12
    Shell.Window.margins.right: 12
    Shell.Window.margins.bottom: 6
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone
    onVisibleChanged: if(visible) dismiss.restart()
    Timer {id:dismiss; interval:12000; onTriggered: if(hover.hovered) restart(); else hub.bar.menu=""}
    component Tile: Rectangle {
        required property string label
        required property string action
        property string sub: ""
        radius:15; color:mouse.containsMouse?"#365374":"#24354e"; border.color:"#22c4e3ff"
        Column {
            anchors.centerIn:parent; width:parent.width-12; spacing:4
            Text {text:parent.parent.label; color:"white"; font.weight:Font.DemiBold; font.pixelSize:14; anchors.horizontalCenter:parent.horizontalCenter}
            Text {visible:!!text; width:parent.width; text:parent.parent.sub; textFormat:Text.PlainText; horizontalAlignment:Text.AlignHCenter; color:"#9abbdf"; font.pixelSize:12; elide:Text.ElideRight}
        }
        MouseArea {id:mouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
            onClicked: {
                const a=parent.action
                if(["up","down","mute"].includes(a)){console.log("launch:"+a); refresh.restart()}
                else hub.bar.launch(a)
            }}
    }
    Timer { id:refresh; interval:4200; onTriggered:hub.bar.read("status") }
    Rectangle {
        anchors.fill:parent; radius:26; border.color:"#577aa6"
        gradient:Gradient {GradientStop {position:0; color:"#fa1c3554"} GradientStop {position:1; color:"#fc0a1426"}}
        HoverHandler {id:hover}
        Text {x:23; y:19; text:hub.apps?"Applications":"Control Centre"; font.pixelSize:22; font.bold:true; color:"#f2f8ff"}
        Rectangle {
            anchors.right:parent.right; anchors.rightMargin:20; y:18; width:30; height:30; radius:15; color:"#22d0deff"
            Text { anchors.centerIn:parent; text:"×"; font.pixelSize:20; color:"white" }
            MouseArea {anchors.fill:parent; onClicked:hub.bar.menu=""}
        }
        Grid {
            visible:hub.apps; x:18; y:68; columns:4; spacing:4
            Repeater {
                model:8
                delegate:Rectangle {
                    required property int index
                    width:(hub.width-48)/4; height:86; radius:16; color:hit.containsMouse?"#24d9edff":"transparent"
                    Image {width:48; height:48; y:7; anchors.horizontalCenter:parent.horizontalCenter; source:"icons/"+(hub.bar.apps[parent.index]||"app")+".svg"}
                    Text {anchors.horizontalCenter:parent.horizontalCenter; y:61; color:"white"; font.pixelSize:12; text:hub.bar.names[parent.index]||"Search"}
                    MouseArea {id:hit; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:hub.bar.launch(hub.bar.apps[parent.index]||"launcher")}
                }
            }
        }
        Column {
            visible:!hub.apps; x:20; y:65; spacing:10
            Row {spacing:10
                Tile {width:(hub.width-50)/2; height:68; label:"Network"; sub:hub.bar.info.network||"Offline"; action:"network"}
                Tile {width:(hub.width-50)/2; height:68; label:"Settings"; sub:"Personalise Frost"; action:"settings"}
            }
            Row {spacing:8
                Tile {width:50; height:54; label:"−"; action:"down"}
                Tile {width:hub.width-156; height:54; label:hub.bar.info.muted?"Muted":"Sound   "+(hub.bar.info.sound??"–")+"%"; action:"mute"}
                Tile {width:50; height:54; label:"+"; action:"up"}
            }
            Row {spacing:10
                Tile {width:(hub.width-50)/2; height:54; label:"Lock screen"; action:"lock"}
                Tile {width:(hub.width-50)/2; height:54; label:"Terminal"; action:"terminal"}
            }
        }
        Column {
            x:20; width:parent.width-40; anchors.bottom:parent.bottom; anchors.bottomMargin:17; spacing:9
            Row {
                spacing:8
                Repeater {
                    model: ["KDE","Niri","GNOME","Hyprland"]
                    delegate: Rectangle {
                        required property string modelData
                        required property int index
                        width: (hub.width-64)/4; height:41; radius:13
                        border.color:choose.containsMouse?"#a8cdff":"#446797"
                        color:choose.containsMouse?"#2359aa":"#173758"
                        Row {
                            anchors.centerIn:parent; spacing:7
                            Rectangle {width:6; height:6; radius:3; anchors.verticalCenter:parent.verticalCenter; color:["#74abff","#53edcf","#b29aff","#4fcbff"][index]}
                            Text {text:modelData; color:"white"; font.pixelSize:12; font.weight:Font.DemiBold}
                        }
                        MouseArea {id:choose; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:hub.bar.launch(parent.modelData.toLowerCase())}
                    }
                }
            }
            Text {text:"Meta + Shift + F to return to Frost"; font.pixelSize:12; color:"#9cc0e7"; anchors.horizontalCenter:parent.horizontalCenter}
        }
    }
}
