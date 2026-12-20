import QtQuick
import QtQuick.Window
import org.kde.layershell as Shell
import org.kde.kirigami as K

Window {
    id: win
    required property var bar
    flags: Qt.FramelessWindowHint
    color: "transparent"
    width: Math.min(484,Math.max(320, Screen.width-24))
    height: Math.min(552,Math.max(300, Screen.height-84))
    Shell.Window.anchors: Shell.Window.AnchorLeft | Shell.Window.AnchorBottom
    Shell.Window.layer: Shell.Window.LayerTop
    Shell.Window.scope: "frost-start"
    Shell.Window.margins.left: 12
    Shell.Window.margins.bottom: 6
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityExclusive
    visible: true
    property int category: 0
    property bool list: false
    property bool power: false
    property var catalog: ({user:"",apps:[]})
    readonly property var matches: catalog.apps.filter(a=>
        (!category || a.category===category) && a.search.includes(search.text.trim().toLowerCase()))
    onMatchesChanged: grid.currentIndex=0
    onActiveChanged: if (!active && visible) bar.menu=""
    Component.onCompleted: {
        const req=new XMLHttpRequest()
        req.onload=()=>catalog=JSON.parse(req.responseText)
        req.open("GET",bar.runtime+"apps.json")
        req.send()
        requestActivate()
        search.forceActiveFocus()
    }
    function run(i) { if(matches[i]) bar.launch("desktop:"+matches[i].id) }
    component Caption: Text {
        color:"white"; font.pixelSize:13; textFormat:Text.PlainText
        anchors.centerIn:parent; horizontalAlignment:Text.AlignHCenter; elide:Text.ElideRight
    }
    component Button: Rectangle {
        property string icon:""
        signal clicked()
        width:38; height:36; radius:12
        color:hot.containsMouse?"#395fa2cc":"transparent"
        K.Icon {anchors.centerIn:parent; width:21;height:21;color:"white";isMask:true;source:parent.icon;visible:!!parent.icon}
        MouseArea {id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:parent.clicked()}
    }
    Rectangle {
        anchors.fill:parent; radius:22; border.color:"#536f90"
        gradient:Gradient {GradientStop {position:0;color:"#f52a425f"} GradientStop {position:1;color:"#fa0a192d"}}
        Rectangle {
            x:16; y:16; width:parent.width-32; height:42; radius:13; color:"#36badeff"; border.color:"#46b7dfff"
            K.Icon {x:12;y:11;width:20;height:20;color:"white";isMask:true;source:"edit-find"}
            TextInput {
                id:search; x:42; width:parent.width-78; anchors.verticalCenter:parent.verticalCenter
                color:"white"; font.pixelSize:16; clip:true; focus:true; selectionColor:"#3879cf"
                Text {visible:!search.text; text:"Search anything"; color:"#d0e3ff";font:search.font}
                Keys.onEscapePressed:bar.menu=""
                Keys.onDownPressed:grid.moveCurrentIndexDown()
                Keys.onUpPressed:grid.moveCurrentIndexUp()
                Keys.onRightPressed:if(!text) grid.moveCurrentIndexRight()
                Keys.onLeftPressed:if(!text) grid.moveCurrentIndexLeft()
                onAccepted:win.run(grid.currentIndex)
            }
            Button {anchors.right:parent.right;y:3;icon:"window-close";onClicked:bar.menu=""}
        }
        Row {
            x:16;y:70;spacing:5
            Repeater {
                model:["All apps","Productivity","Developing","Multimedia","Games"]
                Button {
                    required property int index
                    required property string modelData
                    width:(win.width-52)/5;height:29;radius:15
                    color:index===win.category?"#def1ff":"#286e9fd6"
                    Caption {text:parent.modelData;font.pixelSize:12;color:parent.index===win.category?"#142d4b":"white"}
                    onClicked:{win.category=index; search.forceActiveFocus()}
                }
            }
        }
        GridView {
            id:grid;x:12;y:111;width:parent.width-24;height:parent.height-179;clip:true
            cellWidth:width/(win.list?1:5);cellHeight:win.list?52:Math.min(90,Math.max(72,Math.floor(height/4)))
            model:win.matches; boundsBehavior:Flickable.StopAtBounds
            Caption {visible:!grid.count;text:"No matching apps";color:"#a1c4ed"}
            delegate:Rectangle {
                required property int index
                required property var modelData
                width:grid.cellWidth;height:grid.cellHeight;radius:14
                color:hit.containsMouse?"#395da4fe":GridView.isCurrentItem?"#215da4fe":"transparent"
                K.Icon {width:win.list?34:42;height:width;x:win.list?10:(parent.width-width)/2;y:8
                    source:modelData.icon;fallback:"application-x-executable"}
                Text {x:win.list?56:3;width:parent.width-x-3;y:win.list?16:55;color:"white";font.pixelSize:12
                    text:modelData.name;textFormat:Text.PlainText;elide:Text.ElideRight
                    horizontalAlignment:win.list?Text.AlignLeft:Text.AlignHCenter}
                MouseArea {id:hit;anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor;onClicked:win.run(index)}
            }
        }
        Rectangle {x:18;y:parent.height-61;width:parent.width-36;height:1;color:"#376994bb"}
        Row {
            x:16;y:parent.height-49;spacing:4
            Button {icon:"user-identity";onClicked:bar.launch("settings")}
            Item {width:win.width-200;height:36; Caption {width:parent.width;text:win.power?"Power off?":win.catalog.user;horizontalAlignment:Text.AlignLeft}}
            Button {icon:win.power?"dialog-ok":"system-shutdown";onClicked:if(win.power) bar.launch("poweroff");else win.power=true}
            Button {icon:win.power?"dialog-cancel":"folder";onClicked:if(win.power) win.power=false;else bar.launch("files")}
            Button {icon:win.list?"view-grid":"view-list-details";onClicked:win.list=!win.list}
        }
    }
}
