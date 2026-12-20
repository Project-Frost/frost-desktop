import QtQuick
import QtQuick.Window
import org.kde.layershell as Shell
import org.kde.kirigami as K

Window {
    id: hub
    required property var bar

    visible: bar.menu!=="" && !bar.away
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    color:"transparent"
    width: Math.min(388, Math.max(320, Screen.width-24))
    height: Math.min(318,Screen.height-80)
    Shell.Window.anchors: Shell.Window.AnchorBottom | Shell.Window.AnchorRight
    Shell.Window.layer: Shell.Window.LayerTop
    Shell.Window.scope: "frost-hub"
    Shell.Window.margins.left: 12
    Shell.Window.margins.right: 12
    Shell.Window.margins.bottom: 6
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone
    onVisibleChanged: if(visible) dismiss.restart()
    Timer {id:dismiss; interval:12000; onTriggered: if(hover.hovered) restart(); else hub.bar.menu=""}
    component Tile: Rectangle {
        id: tile
        required property string label
        required property string action
        required property string icon
        property string sub: ""
        property color tint: "#393548"
        property color ink: "#f8f2ff"
        radius: mouse.containsMouse ? 19 : height/2
        Behavior on radius {NumberAnimation {duration:150}}
        color: mouse.pressed ? Qt.darker(tint,1.15) : tint
        K.Icon {x:18; anchors.verticalCenter:parent.verticalCenter; width:23;height:23;source:tile.icon;isMask:true;color:tile.ink}
        Column {
            x:51; width:parent.width-62; spacing:2; anchors.verticalCenter:parent.verticalCenter
            Text {text:tile.label; color:tile.ink; font.weight:Font.DemiBold; font.pixelSize:15}
            Text {visible:!!text; width:parent.width; text:tile.sub; textFormat:Text.PlainText; color:tile.ink; opacity:.78; font.pixelSize:12; elide:Text.ElideRight}
        }
        MouseArea {id:mouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
            onClicked: {
                if(["up","down","mute"].includes(tile.action)) console.log("launch:"+tile.action)
                else hub.bar.launch(tile.action)
            }}
    }
    Rectangle {
        anchors.fill:parent; radius:34; color:"#211e2c"
        HoverHandler {id:hover}
        Text {x:25;y:20;text:Qt.formatDate(new Date(),"dddd, d MMM");font.pixelSize:21;color:"#f6edff"}
        Rectangle {
            anchors.right:parent.right; anchors.rightMargin:18; y:15; width:36;height:36;radius:18;color:"#3d374f"
            K.Icon {anchors.centerIn:parent; width:18;height:18;source:"window-close";isMask:true;color:"white"}
            MouseArea {anchors.fill:parent;onClicked:hub.bar.menu=""}
        }
        Column {
            x:16; y:65; spacing:9
            Row {spacing:8
                Tile {width:(hub.width-40)/2;height:73;label:"Internet";sub:hub.bar.info.network||"Offline";action:"network";icon:"network-wireless";tint:"#d2bfff";ink:"#311c59"}
                Tile {width:(hub.width-40)/2;height:73;label:"Settings";sub:"Personalise";action:"settings";icon:"settings-configure";tint:"#aee9da";ink:"#00382f"}
            }
            Row {spacing:8
                Tile {width:(hub.width-40)/2;height:65;label:"Lock";action:"lock";icon:"system-lock-screen"}
                Tile {width:(hub.width-40)/2;height:65;label:"Terminal";action:"terminal";icon:"utilities-terminal"}
            }
            Row {spacing:8
                Tile {width:56;height:58;label:"";icon:"list-remove";action:"down"}
                Tile {width:hub.width-160;height:58;label:hub.bar.info.muted?"Muted":"Sound   "+(hub.bar.info.sound??0)+"%";action:"mute"
                    icon:hub.bar.info.muted?"audio-volume-muted":"audio-volume-high"; tint:"#ffcfbc"; ink:"#512515"}
                Tile {width:56;height:58;label:"";icon:"list-add";action:"up"}
            }
        }
    }
}
