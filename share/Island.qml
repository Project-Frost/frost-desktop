import QtQuick
import QtQuick.Window
import org.kde.plasma.private.mpris as Media

Item {
    id:island
    required property var bar
    readonly property var theme:bar.theme
    readonly property bool expanded:bar.menu==="island"
    property int offset:0
    focus:expanded
    Keys.onEscapePressed:bar.menu=""
    onExpandedChanged:{
        if(expanded) {
            forceActiveFocus()
            closeTimer.restart()
        } else {
            offset=0
            closeTimer.stop()
        }
    }
    onVisibleChanged:if(!visible && expanded) bar.menu=""
    Media.Mpris2Model {id:sources}
    readonly property var player:sources.currentPlayer
    readonly property bool playing:!!player && player.playbackStatus===Media.PlaybackStatus.Playing
    readonly property date today:theme.now
    width:expanded ? 338 : player ? 280 : 212
    height:expanded ? (player ? 152 : 337) : 61
    Timer {id:closeTimer; interval:10000; onTriggered:if(hover.hovered) restart(); else island.bar.menu=""}
    Surface {
        id:pane
        anchors.fill:parent; anchors.margins:9; anchors.topMargin:12
        fill:island.theme.glass; edge:island.theme.edge; radius:island.expanded?28:20
        HoverHandler {id:hover}
        Item {
            width:parent.width; height:40
            Glyph {
                x:16; anchors.verticalCenter:parent.verticalCenter; width:17; height:17
                name:island.player?"note":"calendar"; ink:island.theme.accent
            }
            Text {
                x:42; width:parent.width-79; height:parent.height
                text:island.player?(island.player.track || island.player.identity):Qt.formatDate(island.today,island.expanded?"dddd, d MMMM":"ddd, d MMM")
                font {family:island.theme.font; weight:Font.DemiBold; pixelSize:14}
                color:"white"; verticalAlignment:Text.AlignVCenter
                textFormat:Text.PlainText
                elide:Text.ElideRight; horizontalAlignment:Text.AlignHCenter
            }
            Glyph {
                anchors {right:parent.right;rightMargin:14;verticalCenter:parent.verticalCenter}
                name:"down"; ink:island.theme.accent; width:16; height:16; rotation:island.expanded?180:0
            }
            MouseArea {
                anchors.fill:parent; cursorShape:Qt.PointingHandCursor
                onClicked:island.bar.openMenu("island")
            }
        }
        Loader {
            active:island.expanded
            width:parent.width; y:46
            sourceComponent:island.player?mediaPane:calendar
        }
    }
    component Control:Rectangle {
        id:ctrl
        required property string icon
        signal clicked()
        width:38; height:36; radius:18
        color:hot.containsMouse?island.theme.accent:"#22ffffff"
        Glyph {anchors.centerIn:parent; name:ctrl.icon; ink:hot.containsMouse?island.theme.deep:"white"; width:18; height:18}
        MouseArea {
            id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
            onClicked:{ctrl.clicked(); closeTimer.restart()}
        }
    }
    Component {
        id:mediaPane
        Column {
            spacing:10
            Text {
                anchors.horizontalCenter:parent.horizontalCenter
                width:parent.width-36; text:island.player ? island.player.artist || island.player.identity : ""
                color:island.theme.accent; horizontalAlignment:Text.AlignHCenter
                textFormat:Text.PlainText; elide:Text.ElideRight
            }
            Row {
                anchors.horizontalCenter:parent.horizontalCenter; spacing:12
                Control {width:55; icon:"previous"; onClicked:if(island.player) island.player.Previous()}
                Control {width:78; icon:island.playing?"pause":"play"; onClicked:if(island.player) island.player.PlayPause()}
                Control {width:55; icon:"next"; onClicked:if(island.player) island.player.Next()}
            }
        }
    }
    Component {
        id:calendar
        Column {
            id:month
            spacing:4
            readonly property date first:new Date(island.today.getFullYear(),island.today.getMonth()+island.offset,1)
            readonly property int shift:(first.getDay()+6)%7
            readonly property int days:new Date(first.getFullYear(),first.getMonth()+1,0).getDate()
            Row {
                anchors.horizontalCenter:parent.horizontalCenter
                Control {icon:"left";onClicked:island.offset--}
                Text {
                    width:194; height:36; text:Qt.formatDate(month.first,"MMMM yyyy"); color:"white"
                    horizontalAlignment:Text.AlignHCenter; verticalAlignment:Text.AlignVCenter
                    font.pixelSize:16; font.weight:Font.DemiBold
                    MouseArea {anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:island.offset=0}
                }
                Control {icon:"right";onClicked:island.offset++}
            }
            Grid {
                columns:7; anchors.horizontalCenter:parent.horizontalCenter
                Repeater {
                    model:49
                    Item {
                        required property int index
                        readonly property int day:index-6-month.shift
                        readonly property bool current:!island.offset && index>=7 && day===island.today.getDate()
                        width:40; height:30
                        Rectangle {anchors.centerIn:parent; visible:parent.current; width:29; height:29; radius:15; color:island.theme.accent}
                        Text {
                            anchors.centerIn:parent
                            text:parent.index<7 ? ["M","T","W","T","F","S","S"][parent.index] : parent.day>0 && parent.day<=month.days ? parent.day : ""
                            font.pixelSize:13; font.weight:parent.current?Font.Bold:Font.Normal
                            color:parent.index<7?island.theme.accent:parent.current?island.theme.deep:"#faf5ff"
                        }
                    }
                }
            }
        }
    }
}
