import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as K

FocusScope {
    focus:true
    id: win
    required property var bar
    readonly property var theme:bar.theme
    width: Math.min(524,Math.max(300,Screen.width-24))
    height: Math.min(607,Math.max(285,Screen.height-bar.height-70))
    property int category: 0
    property bool list: false
    property bool power: false
    property var catalog: ({user:"",apps:[]})
    readonly property string query:search.text.trim().toLowerCase()
    readonly property var matches: catalog.apps.filter(a=>
        (!category || a.category===category) && a.search.includes(query))
    onMatchesChanged: {
        grid.currentIndex=0
        grid.positionViewAtBeginning()
    }

    Component.onCompleted: {
        const req=new XMLHttpRequest()
        req.onload=()=>{ if(req.responseText) catalog=JSON.parse(req.responseText) }
        req.open("GET",bar.runtime+"apps.json")
        req.send()
        search.forceActiveFocus()
    }
    function run(i) {
        const entry=matches[i]
        if(entry) bar.launch(entry.id==="foot.desktop" ? "terminal" : "desktop:"+entry.id)
    }
    component Button: Rectangle {
        id: button
        required property string icon
        required property string hint
        property color tint:win.theme.container
        signal clicked()
        width:40; height:40; radius:hot.containsMouse ? 14 : 20
        color:hot.containsMouse ? win.theme.accent : tint
        Behavior on radius {NumberAnimation{duration:120}}
        Glyph {
            anchors.centerIn:parent; width:20; height:20; name:button.icon
            ink:hot.containsMouse ? win.theme.deep : win.theme.ink
        }
        Controls.ToolTip.visible:hot.containsMouse
        Controls.ToolTip.delay:420
        Controls.ToolTip.text:hint
        Accessible.name:hint
        MouseArea { id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:button.clicked() }
    }
    Surface {
        id: pane
        anchors.fill:parent; anchors.margins:4; anchors.bottomMargin:9
        radius:34; fill:win.theme.surface; edge:win.theme.edge
        opacity:0
        NumberAnimation on opacity { from:0; to:1; duration:135 }
        Rectangle {
            x:18; y:18; width:parent.width-36; height:52; radius:26
            color:win.theme.container
            Glyph { x:17; anchors.verticalCenter:parent.verticalCenter; name:"search"; ink:win.theme.primary }
            TextInput {
                id:search
                x:53; width:parent.width-106; anchors.verticalCenter:parent.verticalCenter
                color:win.theme.ink; font.pixelSize:17; font.family:win.theme.font
                clip:true; focus:true; selectByMouse:true
                selectionColor:win.theme.primary; selectedTextColor:win.theme.contrast
                Text {visible:!search.text; text:"Search apps"; color:win.theme.sub; font:search.font}
                Keys.onEscapePressed:if(win.power) win.power=false; else win.bar.menu=""
                Keys.onDownPressed:grid.moveCurrentIndexDown()
                Keys.onUpPressed:grid.moveCurrentIndexUp()
                Keys.onRightPressed:if(!text) grid.moveCurrentIndexRight()
                Keys.onLeftPressed:if(!text) grid.moveCurrentIndexLeft()
                Keys.onTabPressed:win.category=(win.category+1)%5
                Keys.onBacktabPressed:win.category=(win.category+4)%5
                onTextChanged:win.power=false
                onAccepted:win.run(grid.currentIndex)
            }
            Button {
                anchors.right:parent.right; anchors.rightMargin:6; y:6
                icon:"close"; hint:search.text ? "Clear search" : "Close menu"
                onClicked:if(search.text) search.clear(); else win.bar.menu=""
            }
        }
        Flickable {
            x:18; y:83; width:parent.width-36; height:34; clip:true
            contentWidth:cats.width; boundsBehavior:Flickable.StopAtBounds
            Row {
                id:cats
                spacing:6
                Repeater {
                    model:["All apps","Productivity","Dev tools","Multimedia","Games"]
                    Rectangle {
                        required property int index
                        required property string modelData
                        readonly property bool selected:index===win.category
                        width:tag.implicitWidth+22; height:33; radius:17
                        color:selected ? win.theme.primary : catHit.containsMouse ? win.theme.accent : win.theme.container
                        Text {
                            id:tag; anchors.centerIn:parent; text:parent.modelData
                            font {pixelSize:13; weight:Font.DemiBold; family:win.theme.font}
                            color:parent.selected ? win.theme.contrast : catHit.containsMouse ? win.theme.deep : win.theme.ink
                        }
                        MouseArea {
                            id:catHit; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                            onClicked:{win.category=parent.index; win.power=false; search.forceActiveFocus()}
                        }
                    }
                }
            }
        }
        GridView {
            id:grid
            x:16; y:132
            width:parent.width-32; height:parent.height-y-77
            cellWidth:Math.floor(width/(win.list ? 1 : Math.max(3,Math.floor(width/91))))
            cellHeight: win.list ? 55 : 94
            model:win.matches; clip:true; boundsBehavior:Flickable.StopAtBounds
            Controls.ScrollBar.vertical:Controls.ScrollBar{width:5}
            delegate: Rectangle {
                id:app
                required property var modelData
                required property int index
                readonly property bool localIcon:modelData.icon.startsWith("file:")
                width:grid.cellWidth-2; height:grid.cellHeight-3
                radius:22
                color:hit.pressed ? win.theme.accent : hit.containsMouse || (GridView.isCurrentItem && (win.query || index>0)) ? win.theme.container : "transparent"
                Item {
                    width:win.list ? 36 : 47; height:width; x:win.list?12:Math.round((parent.width-width)/2); y:win.list?8:9
                    scale: hit.containsMouse ? 1.07 : 1
                    Behavior on scale {NumberAnimation{duration:125}}
                    Image {
                        anchors.fill:parent; visible:app.localIcon; sourceSize.width:96
                        source:visible ? app.modelData.icon : ""
                        fillMode:Image.PreserveAspectFit
                    }
                    K.Icon {
                        anchors.fill:parent; visible:!app.localIcon
                        source:visible ? app.modelData.icon : ""; fallback:"application-x-executable"
                    }
                }
                Text {
                    id:name; x:win.list?62:4; width:parent.width-x-4; y:win.list?16:61
                    color:hit.pressed ? win.theme.deep : win.theme.ink
                    text:app.modelData.name; textFormat:Text.PlainText
                    font { pixelSize:win.list ? 14 : 12; family:win.theme.font; weight:Font.Medium }
                    elide:Text.ElideRight; horizontalAlignment:win.list?Text.AlignLeft:Text.AlignHCenter
                }
                Controls.ToolTip.visible:name.truncated && hit.containsMouse
                Controls.ToolTip.text:app.modelData.name
                Controls.ToolTip.delay:380
                MouseArea {
                    id:hit; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                    onClicked:win.run(app.index)
                }
            }
            Text {
                anchors.centerIn:parent; visible:!grid.count; color:win.theme.sub
                font.pixelSize:15; text:"No matching apps"
            }
        }
        Rectangle {x:23; y:parent.height-71; width:parent.width-46; height:1; color:win.theme.container}
        Row {
            x:20; y:parent.height-56; spacing:8
            Rectangle {
                height:40; width:40; radius:20; color:win.theme.warm
                Text {
                    anchors.centerIn:parent; color:win.theme.deep; font.bold:true; font.pixelSize:18
                    text:win.catalog.user.charAt(0).toUpperCase()
                }
                MouseArea {anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:win.bar.launch("settings")}
            }
            Text {
                width:pane.width-232; height:40; text:win.power?"Power off?":win.catalog.user
                font {pixelSize:15; family:win.theme.font; weight:Font.DemiBold}
                color:win.theme.ink; textFormat:Text.PlainText
                elide:Text.ElideRight; verticalAlignment:Text.AlignVCenter
            }
            Button {icon:win.list?"grid":"list"; hint:win.list?"Grid view":"List view"; onClicked:win.list=!win.list}
            Button {
                icon:win.power?"close":"folder"; hint:win.power?"Cancel":"Files"
                onClicked:if(win.power) win.power=false; else win.bar.launch("files")
            }
            Button {
                icon:win.power?"check":"power"; tint:win.power?"#ef907c":win.theme.container
                hint:win.power?"Confirm power off":"Power off"
                onClicked:if(win.power) win.bar.launch("poweroff"); else win.power=true
            }
        }
    }
}
