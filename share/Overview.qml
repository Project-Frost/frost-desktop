import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

FocusScope {
    focus:true
    id:win
    required property var bar
    readonly property var theme:bar.theme
    readonly property var windows:bar.tasks.windows
    width:Math.min(468,Screen.width-24)
    height:Math.min(Screen.height-bar.height-70, (bar.nativeHypr?163:103)+Math.max(1,Math.min(windows.length,6))*64)

    Component.onCompleted:list.forceActiveFocus()
    function select(row) {
        if(row && !row.active) bar.activate(row.id)
        else bar.menu=""
    }
    Surface {
        id:pane
        anchors.fill:parent; anchors.margins:4; anchors.bottomMargin:9
        fill:win.theme.surface; edge:win.theme.edge; radius:32
        Text {
            x:23; y:19; text:"Windows"; color:win.theme.ink
            font {family:win.theme.font; weight:Font.DemiBold; pixelSize:22}
        }
        Rectangle {
            anchors.right:parent.right; anchors.rightMargin:18; y:14
            width:38; height:38; radius:19; color:closeMouse.containsMouse ? win.theme.accent : win.theme.container
            Glyph {anchors.centerIn:parent; name:"close"; width:19; height:19; ink:closeMouse.containsMouse?win.theme.deep:win.theme.ink}
            MouseArea {id:closeMouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:win.bar.menu=""}
        }
        Row {
            id:row
            x:18; y:66; spacing:4; visible:win.bar.nativeHypr
            Repeater {
                model:10
                Rectangle {
                    id:space
                    required property int index
                    readonly property bool chosen:win.bar.tasks.workspace===index+1
                    width:(pane.width-72)/10; height:36; radius:18
                    color:chosen ? win.theme.primary : selectSpace.containsMouse ? win.theme.accent : win.theme.container
                    Text {
                        anchors.centerIn:parent; text:space.index+1; font.pixelSize:13; font.weight:Font.Bold
                        color:space.chosen?win.theme.contrast:selectSpace.containsMouse?win.theme.deep:win.theme.ink
                    }
                    MouseArea {
                        id:selectSpace; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        onClicked:win.bar.workspace(space.index+1)
                    }
                }
            }
        }
        ListView {
            id:list
            x:16; y:win.bar.nativeHypr ? 116 : 61
            width:parent.width-32; height:parent.height-y-17
            focus:true; clip:true; model:win.windows; boundsBehavior:Flickable.StopAtBounds
            Keys.onEscapePressed:win.bar.menu=""
            Keys.onReturnPressed:win.select(win.windows[currentIndex])
            Keys.onEnterPressed:win.select(win.windows[currentIndex])
            Controls.ScrollBar.vertical:Controls.ScrollBar{width:5}
            Text {
                anchors.centerIn:parent; visible:!list.count; text:"No open windows"
                font.pixelSize:15; color:win.theme.sub
            }
            delegate:Item {
                id:entry
                required property var modelData
                required property int index
                width:list.width; height:64
                Rectangle {
                    width:parent.width; height:59; radius:21
                    color:hit.containsMouse || entry.ListView.isCurrentItem ? win.theme.container : "transparent"
                    Image {
                        x:12; y:10; width:39; height:39; sourceSize.width:82
                        source:"icons/"+win.bar.keyFor(entry.modelData)+".svg"
                    }
                    Text {
                        x:64; width:parent.width-118; y:9; font.pixelSize:14; font.weight:Font.DemiBold
                        text:entry.modelData.title; textFormat:Text.PlainText
                        color:win.theme.ink; elide:Text.ElideRight
                    }
                    Text {
                        x:64; width:parent.width-118; y:31; font.pixelSize:12; color:win.theme.sub
                        text:entry.modelData.minimized?"Minimized":entry.modelData.app
                        textFormat:Text.PlainText; elide:Text.ElideRight
                    }
                    Rectangle {
                        visible:win.bar.nativeHypr && entry.modelData.workspace>0
                        anchors.right:parent.right; anchors.rightMargin:13; y:15
                        width:28; height:28; radius:14; color:entry.modelData.active?win.theme.cool:win.theme.accent
                        Text {anchors.centerIn:parent; text:entry.modelData.workspace || ""; color:win.theme.deep; font.weight:Font.DemiBold}
                    }
                    MouseArea {
                        id:hit; anchors.fill:parent; cursorShape:Qt.PointingHandCursor; hoverEnabled:true
                        onClicked:win.select(entry.modelData)
                    }
                }
            }
        }
    }
}
