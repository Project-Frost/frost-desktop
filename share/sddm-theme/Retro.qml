// The sign-in screen of Frost Retro. Main.qml shows it while that desktop is chosen.
import QtQuick
import QtQuick.Controls as Controls

Item {
    id:screen
    required property var host
    required property var people
    required property var places
    property alias entry:password
    property string menu:""             // desktops, power or ""
    readonly property bool several:people.count>1
    readonly property string failure:host.waiting ? "" : host.message

    Image {anchors.fill:parent; source:"login.jpg"; fillMode:Image.PreserveAspectCrop}

    component Words:Text {
        color:"white"; textFormat:Text.PlainText; elide:Text.ElideRight
        font {family:"Noto Sans"; pixelSize:15}
        style:Text.Raised; styleColor:"#90062038"
    }
    // The framed picture of a user.
    component Portrait:Rectangle {
        id:portrait
        property string name
        property bool lit:false
        width:126; height:width; radius:width*.075
        color:lit ? "#8cd8f4ff" : "#4affffff"; border {width:1; color:"#c0072540"}
        Rectangle {anchors {fill:parent; margins:1} radius:parent.radius-1; color:"transparent"; border {width:1; color:"#a0ffffff"}}
        Rectangle {
            anchors {fill:parent; margins:parent.width*.09}
            border {width:1; color:"#a0072540"}
            gradient:Gradient {
                GradientStop {position:0; color:"#a5dcff"}
                GradientStop {position:.5; color:"#4b9bdc"}
                GradientStop {position:1; color:"#1d62a8"}
            }
            Words {
                anchors.centerIn:parent; text:(portrait.name || "F").charAt(0).toUpperCase()
                font {pixelSize:portrait.width*.44; weight:Font.Light}
            }
            Rectangle {x:1; y:1; width:parent.width-2; height:parent.height*.46; gradient:Gradient {GradientStop {position:0; color:"#70ffffff"} GradientStop {position:1; color:"#14ffffff"}}}
        }
    }
    component Field:Controls.TextField {
        id:field
        width:226; height:30; leftPadding:9; rightPadding:9; clip:true
        color:"#1b2733"; font {family:"Noto Sans"; pixelSize:14}
        placeholderTextColor:"#7c8894"; selectionColor:"#3399ff"; selectedTextColor:"white"
        background:Rectangle {radius:3; color:"white"; border {width:1; color:field.activeFocus ? "#3c9fe0" : "#5b7189"}}
    }
    // Buttons at the edges of the screen.
    component Glossy:Rectangle {
        id:gloss
        property string text
        property bool red:false
        property bool held:false
        signal clicked()
        readonly property bool over:reach.containsMouse || held
        height:34; radius:4; border {width:1; color:"#d0072540"}
        gradient:Gradient {
            GradientStop {position:0; color:gloss.red ? (gloss.over ? "#ffb39c" : "#e88f78") : gloss.over ? "#b0dff4ff" : "#70ffffff"}
            GradientStop {position:.49; color:gloss.red ? (gloss.over ? "#ea5b3a" : "#c8452a") : gloss.over ? "#7089c9ef" : "#2cffffff"}
            GradientStop {position:.51; color:gloss.red ? (gloss.over ? "#d23412" : "#a52308") : gloss.over ? "#704fa8dc" : "#18ffffff"}
            GradientStop {position:1; color:gloss.red ? (gloss.over ? "#ff8a5c" : "#d9583a") : gloss.over ? "#a0a8e2ff" : "#48ffffff"}
        }
        Rectangle {anchors {fill:parent; margins:1} radius:3; color:"transparent"; border {width:1; color:"#70ffffff"}}
        Words {anchors {fill:parent; leftMargin:8; rightMargin:8} text:gloss.text; horizontalAlignment:Text.AlignHCenter; verticalAlignment:Text.AlignVCenter; font.pixelSize:14}
        MouseArea {id:reach; anchors.fill:parent; hoverEnabled:true; onClicked:gloss.clicked()}
    }
    component Sheet:Rectangle {
        id:sheet
        property var rows:[]
        property int chosen:-1
        signal picked(int index)
        height:Math.min(screen.height-120,lines.contentHeight+8); radius:3
        color:"#f6f9fc"; border {width:1; color:"#8795a5"}
        ListView {
            id:lines
            anchors {fill:parent; margins:4}
            clip:true; model:sheet.rows; boundsBehavior:Flickable.StopAtBounds
            delegate:Rectangle {
                required property int index
                required property var modelData
                width:lines.width; height:30; radius:3
                border {width:over.containsMouse || index===sheet.chosen ? 1 : 0; color:"#84acdd"}
                color:over.containsMouse ? "#d5e8fc" : index===sheet.chosen ? "#e6f1fd" : "transparent"
                Text {
                    anchors {fill:parent; leftMargin:12; rightMargin:8}
                    text:parent.modelData; textFormat:Text.PlainText; elide:Text.ElideRight; verticalAlignment:Text.AlignVCenter
                    color:"#1b2733"; font {family:"Noto Sans"; pixelSize:14; bold:parent.index===sheet.chosen}
                }
                MouseArea {id:over; anchors.fill:parent; hoverEnabled:true; onClicked:sheet.picked(parent.index)}
            }
        }
    }

    Column {
        anchors {horizontalCenter:parent.horizontalCenter; verticalCenter:parent.verticalCenter; verticalCenterOffset:-24}
        spacing:12
        Portrait {anchors.horizontalCenter:parent.horizontalCenter; name:screen.people.currentText || screen.host.typedName; lit:true}
        Words {
            visible:!!screen.people.currentText; anchors.horizontalCenter:parent.horizontalCenter
            width:Math.min(implicitWidth,screen.width-40); text:screen.people.currentText; font.pixelSize:27
        }
        Field {
            id:typed
            visible:!screen.people.currentText && !screen.host.waiting; anchors.horizontalCenter:parent.horizontalCenter
            placeholderText:"User name"; onTextEdited:screen.host.typedName=text; onAccepted:password.forceActiveFocus()
        }
        // The password, or the ring while signing in.
        Item {
            anchors.horizontalCenter:parent.horizontalCenter
            width:226; height:34
            Field {
                id:password
                anchors.verticalCenter:parent.verticalCenter; visible:!screen.host.waiting
                placeholderText:"Password"; echoMode:TextInput.Password; focus:true
                onAccepted:screen.host.login()
                Component.onCompleted:forceActiveFocus()
            }
            Rectangle {
                id:go
                visible:!screen.host.waiting
                anchors {left:password.right; leftMargin:9; verticalCenter:parent.verticalCenter}
                width:32; height:32; radius:16; border {width:1; color:"#d0072540"}
                gradient:Gradient {
                    GradientStop {position:0; color:press.containsMouse ? "#d8f3ff" : "#9fd2f5"}
                    GradientStop {position:.5; color:press.containsMouse ? "#4db4f0" : "#2f83c6"}
                    GradientStop {position:1; color:press.containsMouse ? "#a4e6ff" : "#6fc0ee"}
                }
                Rectangle {anchors {fill:parent; margins:1} radius:15; color:"transparent"; border {width:1; color:"#90ffffff"}}
                Canvas {
                    anchors.centerIn:parent; width:16; height:14
                    onPaint:{
                        const c=getContext("2d"); c.lineWidth=2.6; c.lineCap="round"; c.lineJoin="round"; c.strokeStyle="white"
                        c.beginPath(); c.moveTo(2,7); c.lineTo(14,7); c.moveTo(9,2); c.lineTo(14,7); c.lineTo(9,12); c.stroke()
                    }
                }
                MouseArea {id:press; anchors.fill:parent; hoverEnabled:true; onClicked:screen.host.login()}
            }
            Row {
                visible:screen.host.waiting; anchors.centerIn:parent; spacing:12
                Item {
                    width:26; height:26
                    RotationAnimator on rotation {from:0; to:360; duration:1100; loops:Animation.Infinite; running:screen.host.waiting}
                    Repeater {
                        model:9
                        Rectangle {
                            required property int index
                            x:11+11*Math.cos(index*.6); y:11+11*Math.sin(index*.6); width:4.5; height:4.5; radius:2.3
                            color:"#dff6ff"; opacity:.12+index*.11
                        }
                    }
                }
                Words {text:"Welcome"; font.pixelSize:21; anchors.verticalCenter:parent.verticalCenter}
            }
        }
        Words {
            anchors.horizontalCenter:parent.horizontalCenter; height:20
            text:screen.failure || (typeof keyboard!=="undefined" && keyboard.capsLock ? "Caps Lock is on" : "")
        }
        // Other people who use this computer.
        Row {
            visible:screen.several && !screen.host.waiting; anchors.horizontalCenter:parent.horizontalCenter; spacing:18
            Repeater {
                model:screen.several ? Math.min(screen.people.count,Math.max(2,Math.floor((screen.width-60)/100))) : 0
                Item {
                    id:person
                    required property int index
                    width:82; height:92
                    Portrait {anchors.horizontalCenter:parent.horizontalCenter; width:62; name:screen.people.textAt(person.index); lit:person.index===screen.people.currentIndex || choose.containsMouse}
                    Words {y:68; width:parent.width; horizontalAlignment:Text.AlignHCenter; text:screen.people.textAt(person.index); font.pixelSize:13}
                    MouseArea {id:choose; anchors.fill:parent; hoverEnabled:true; onClicked:{screen.people.currentIndex=person.index; password.forceActiveFocus()}}
                }
            }
        }
    }

    Row {
        visible:screen.width>700
        anchors {horizontalCenter:parent.horizontalCenter; bottom:parent.bottom; bottomMargin:30}
        spacing:10
        Image {width:38; height:38; sourceSize:Qt.size(76,76); source:"orb.svg"}
        Words {anchors.verticalCenter:parent.verticalCenter; text:"Frost Linux"; font.pixelSize:25}
        Words {anchors.verticalCenter:parent.verticalCenter; anchors.verticalCenterOffset:3; text:"Retro"; font {pixelSize:19; weight:Font.Light}}
    }

    MouseArea {anchors.fill:parent; visible:screen.menu!==""; onClicked:screen.menu=""}
    Glossy {
        id:desktops
        visible:screen.places.count>1 && !screen.host.waiting
        anchors {left:parent.left; bottom:parent.bottom; margins:30}
        width:150; text:screen.places.currentText+"  ▴"; held:screen.menu==="desktops"
        onClicked:screen.menu=screen.menu==="desktops" ? "" : "desktops"
    }
    Sheet {
        visible:screen.menu==="desktops"
        anchors {left:desktops.left; bottom:desktops.top; bottomMargin:5}
        width:240; chosen:screen.places.currentIndex
        rows:{const names=[]; for(let i=0;i<screen.places.count;i++) names.push(screen.places.textAt(i)); return names}
        onPicked:index=>{screen.menu=""; password.forceActiveFocus(); screen.places.currentIndex=index}
    }
    Glossy {
        id:more
        visible:rest.rows.length>0
        anchors {right:parent.right; bottom:parent.bottom; margins:30}
        width:26; text:"▴"; red:true; held:screen.menu==="power"
        onClicked:screen.menu=screen.menu==="power" ? "" : "power"
    }
    Glossy {
        visible:sddm.canPowerOff
        anchors {right:more.visible ? more.left : parent.right; rightMargin:more.visible ? 2 : 30; bottom:parent.bottom; bottomMargin:30}
        width:112; text:"Shut down"; red:true
        onClicked:sddm.powerOff()
    }
    Sheet {
        id:rest
        readonly property bool restart:sddm.canReboot
        visible:screen.menu==="power"
        anchors {right:more.right; bottom:more.top; bottomMargin:5}
        width:150
        rows:(restart ? ["Restart"] : []).concat(sddm.canSuspend ? ["Sleep"] : [])
        onPicked:index=>{screen.menu=""; if(rows[index]==="Restart") sddm.reboot(); else sddm.suspend()}
    }
}
