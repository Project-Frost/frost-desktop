import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

FocusScope {
    focus:true
    id: hub
    required property var bar
    readonly property var theme:bar.theme
    property bool styling:false
    width:Math.min(432,Math.max(300,Screen.width-24))
    height:Math.min(380,Screen.height-bar.height-60)
    component Tile: Rectangle {
        id: tile
        required property string label
        required property string icon
        property string sub: ""
        property color tint: hub.theme.container
        property color ink: hub.theme.ink
        signal clicked()
        height:70; width:(pane.width-48)/2
        radius: mouse.containsMouse ? 19 : height/2
        Behavior on radius {NumberAnimation {duration:160; easing.type:Easing.OutCubic}}
        color:mouse.pressed ? Qt.darker(tint,1.12) : tint
        Glyph {x:18; anchors.verticalCenter:parent.verticalCenter; name:tile.icon; ink:tile.ink}
        Column {
            x:51; width:parent.width-62; spacing:2; anchors.verticalCenter:parent.verticalCenter
            Text {text:tile.label; color:tile.ink; font.weight:Font.DemiBold; font.pixelSize:15}
            Text {visible:!!text; width:parent.width; text:tile.sub; textFormat:Text.PlainText; color:tile.ink; opacity:.78; font.pixelSize:12; elide:Text.ElideRight}
        }
        MouseArea {id:mouse; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:tile.clicked()}
    }
    component Round: Rectangle {
        id:round
        required property string icon
        required property string hint
        signal clicked()
        width:42; height:42; radius:21
        color:hot.containsMouse ? hub.theme.accent : hub.theme.container
        Glyph {anchors.centerIn:parent; name:round.icon; ink:hot.containsMouse?hub.theme.deep:hub.theme.ink}
        Controls.ToolTip.visible:hot.containsMouse
        Controls.ToolTip.delay:420
        Controls.ToolTip.text:hint
        Accessible.name:hint
        MouseArea {id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:round.clicked()}
    }
    Surface {
        id:pane
        anchors.fill:parent; anchors.margins:4; anchors.bottomMargin:9
        radius:35; fill:hub.theme.surface; edge:hub.theme.edge
        focus:true
        Keys.onEscapePressed:if(hub.styling) hub.styling=false; else hub.bar.menu=""
        NumberAnimation on opacity { from:0; to:1; duration:135 }
        Text {
            x:25; y:23; text:hub.styling?"Personalize":"Quick settings"
            font {family:hub.theme.font; pixelSize:22; weight:Font.DemiBold}
            color:hub.theme.ink
        }
        Row {
            anchors.right:parent.right; anchors.rightMargin:19; y:17; spacing:6
            Round {
                icon:hub.theme.night?"sun":"moon"; hint:hub.theme.night?"Light colors":"Dark colors"
                onClicked:hub.theme.preferences.night=!hub.theme.night
            }
            Round {icon:hub.styling?"left":"close";hint:hub.styling?"Back":"Close";onClicked:if(hub.styling) hub.styling=false;else hub.bar.menu=""}
        }
        Loader {
            x:20; y:75; width:parent.width-40; height:parent.height-95
            sourceComponent:hub.styling ? appearance : quick
        }
    }
    Component {
        id:quick
        Column {
            id:tiles
            spacing:10
            Row {
                spacing:8
                Tile {
                    label:"Internet"; sub:hub.bar.info.network||"Offline"; icon:hub.bar.info.network?"wifi":"offline"
                    tint:hub.theme.cool; ink:hub.theme.deep
                    onClicked:hub.bar.launch("network")
                }
                Tile {
                    label:"Personalize"; sub:hub.theme.scene.name; icon:"palette"
                    tint:hub.theme.accent; ink:hub.theme.deep
                    onClicked:hub.styling=true
                }
            }
            Row {
                spacing:8
                Tile {label:"Settings"; icon:"controls"; onClicked:hub.bar.launch("settings")}
                Tile {label:"Terminal"; icon:"terminal"; onClicked:hub.bar.launch("terminal")}
            }
            Row {
                width:tiles.width; height:56; spacing:10
                Round {
                    anchors.verticalCenter:parent.verticalCenter
                    icon:hub.bar.info.muted || !hub.bar.info.sound ? "mute":"sound"
                    hint:hub.bar.info.muted ? "Unmute" : "Mute"
                    onClicked:console.log("launch:mute")
                }
                Controls.Slider {
                    id:vol
                    anchors.verticalCenter:parent.verticalCenter
                    width:parent.width-105; height:46; leftPadding:0; rightPadding:0
                    from:0;to:100;stepSize:1
                    enabled:hub.bar.info.sound!=null
                    value:hub.bar.info.sound??0
                    Accessible.name:"Volume"
                    onMoved:sendLevel.restart()
                    Timer {id:sendLevel; interval:70; onTriggered:console.log("volume:"+Math.round(vol.value))}
                    background:Rectangle {
                        width:vol.availableWidth; height:34; y:6; radius:17
                        color:hub.theme.container
                        Rectangle {
                            width:vol.visualPosition*(parent.width-32)+32
                            height:parent.height; radius:17; color:hub.theme.warm
                        }
                    }
                    handle:Rectangle {
                        x:vol.visualPosition*(vol.availableWidth-width); y:7; width:32; height:32
                        color:"transparent"
                        Rectangle {anchors.centerIn:parent; width:4; height:16; radius:2; color:hub.theme.deep}
                    }
                }
                Text {
                    anchors.verticalCenter:parent.verticalCenter
                    text:vol.enabled ? Math.round(vol.value)+"%" : "—"
                    font.pixelSize:13; font.weight:Font.DemiBold; color:hub.theme.ink
                }
            }
            Item {
                width:tiles.width; height:44
                Text {
                    x:6; anchors.verticalCenter:parent.verticalCenter
                    text:hub.bar.info.battery!=null ? (hub.bar.info.charging?"Charging   ":"Battery   ")+hub.bar.info.battery+"%" :
                         Qt.formatDate(hub.theme.now,"dddd, d MMMM")
                    color:hub.theme.sub; font.pixelSize:14
                }
                Round {
                    anchors.right:parent.right; icon:"lock"; hint:"Lock screen"
                    onClicked:hub.bar.launch("lock")
                }
            }
        }
    }
    Component {
        id:appearance
        Column {
            id:choices
            spacing:12
            Text {text:"Wallpaper & colors"; color:hub.theme.sub; font.pixelSize:14; font.weight:Font.DemiBold}
            Row {
                spacing:10
                Repeater {
                    model:hub.theme.scenes
                    Column {
                        id:choice
                        required property var modelData
                        readonly property bool chosen:hub.theme.scene.name===modelData.name
                        width:Math.floor((choices.width-20)/3); spacing:6
                        Rectangle {
                            width:parent.width; height:105; radius:22
                            color:choice.modelData.deep
                            // The frame masks picture corners with a single lightweight border.
                            Image {
                                anchors.fill:parent; anchors.margins:8
                                source:choice.modelData.file; sourceSize.width:240
                                fillMode:Image.PreserveAspectCrop; clip:true; cache:false
                            }
                            Rectangle {
                                anchors.fill:parent; color:"transparent"; radius:22
                                border.width:9; border.color:choice.modelData.deep
                            }
                            Rectangle {
                                anchors.fill:parent; color:"transparent"; radius:22
                                border.width:3; border.color:choice.chosen?hub.theme.primary:pic.containsMouse?hub.theme.accent:"transparent"
                            }
                            Rectangle {
                                visible:choice.chosen; anchors.right:parent.right; anchors.top:parent.top; anchors.margins:12
                                width:26; height:26; radius:13; color:hub.theme.primary
                                Glyph {anchors.centerIn:parent; width:16; height:16; name:"check"; ink:hub.theme.contrast; weight:2.8}
                            }
                            MouseArea {
                                id:pic; anchors.fill:parent; cursorShape:Qt.PointingHandCursor; hoverEnabled:true
                                onClicked:hub.theme.preferences.wallpaper=choice.modelData.name
                            }
                        }
                        Text {
                            anchors.horizontalCenter:parent.horizontalCenter
                            text:choice.modelData.name; font.pixelSize:13; color:choice.chosen?hub.theme.primary:hub.theme.sub
                            font.weight:choice.chosen?Font.Bold:Font.Normal
                        }
                    }
                }
            }
            Text {text:"Desktop clock"; color:hub.theme.sub; font.pixelSize:14; font.weight:Font.DemiBold}
            Row {
                spacing:6
                Repeater {
                    model:["Flower","Digital","Off"]
                    Rectangle {
                        required property string modelData
                        readonly property bool chosen:hub.theme.preferences.clock===modelData
                        width:(choices.width-12)/3; height:44; radius:22
                        color:chosen ? hub.theme.primary : select.containsMouse ? hub.theme.accent : hub.theme.container
                        Text {
                            anchors.centerIn:parent; font.pixelSize:14; font.weight:Font.DemiBold
                            color:parent.chosen ? hub.theme.contrast : select.containsMouse ? hub.theme.deep : hub.theme.ink
                            text:parent.modelData
                        }
                        MouseArea {id:select; anchors.fill:parent; cursorShape:Qt.PointingHandCursor; hoverEnabled:true; onClicked:hub.theme.preferences.clock=parent.modelData}
                    }
                }
            }
        }
    }
}
