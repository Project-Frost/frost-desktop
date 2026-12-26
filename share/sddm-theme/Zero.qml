// The sign-in screen of Frost Zero. Main.qml shows it while that desktop is chosen.
import QtQuick
import QtQuick.Controls as Controls

Item {
    id:screen
    required property var host
    required property var people
    required property var places
    property alias entry:password
    property bool choosing:false
    readonly property color bg:"#070b16"
    readonly property color fg:"#d3def2"
    readonly property color accent:"#6ea8ff"
    readonly property color muted:"#8494b5"
    readonly property bool wrong:!host.waiting && !!host.message

    Rectangle {anchors.fill:parent; color:screen.bg}
    Image {anchors.fill:parent; source:"zero.jpg"; fillMode:Image.PreserveAspectCrop}
    Rectangle {anchors.fill:parent; color:screen.bg; opacity:.45}

    component Words:Text {
        color:screen.fg; textFormat:Text.PlainText; elide:Text.ElideRight
        font {family:"JetBrains Mono"; pixelSize:14}
    }
    // Text that can be pressed.
    component Press:Words {
        id:press
        signal clicked()
        color:reach.containsMouse ? screen.accent : screen.fg
        MouseArea {id:reach; anchors.fill:parent; anchors.margins:-8; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:press.clicked()}
    }

    Column {
        anchors.centerIn:parent; anchors.verticalCenterOffset:-20
        width:Math.min(400,screen.width-32); spacing:16
        Words {anchors.horizontalCenter:parent.horizontalCenter; text:Qt.formatTime(screen.host.now,"HH:mm"); font {pixelSize:92; weight:Font.ExtraBold}}
        Words {anchors.horizontalCenter:parent.horizontalCenter; text:Qt.formatDate(screen.host.now,"dddd, d MMMM"); font.pixelSize:15; color:screen.muted}
        Item {width:1; height:18}
        Row {
            anchors.horizontalCenter:parent.horizontalCenter; spacing:18
            visible:!!screen.people.currentText
            Press {visible:screen.people.count>1; text:"‹"; font.pixelSize:18; onClicked:{screen.people.currentIndex=(screen.people.currentIndex-1+screen.people.count)%screen.people.count; password.forceActiveFocus()}}
            Words {text:screen.people.currentText; font.pixelSize:18; width:Math.min(implicitWidth,300)}
            Press {visible:screen.people.count>1; text:"›"; font.pixelSize:18; onClicked:{screen.people.currentIndex=(screen.people.currentIndex+1)%screen.people.count; password.forceActiveFocus()}}
        }
        component Field:Controls.TextField {
            width:parent.width; height:50; leftPadding:16; rightPadding:16; clip:true
            color:screen.fg; placeholderTextColor:screen.muted; selectionColor:screen.accent; selectedTextColor:screen.bg
            font {family:"JetBrains Mono"; pixelSize:15}
            enabled:!screen.host.waiting
        }
        Field {
            visible:!screen.people.currentText
            placeholderText:"User name"; onTextEdited:screen.host.typedName=text; onAccepted:password.forceActiveFocus()
            background:Rectangle {color:"#e6070b16"; border {width:2; color:parent.activeFocus ? screen.accent : "#52617f"}}
        }
        Field {
            id:password
            placeholderText:screen.host.waiting ? "" : "Password"; echoMode:TextInput.Password; focus:true
            background:Rectangle {color:"#e6070b16"; border {width:2; color:screen.wrong ? "#ff7a93" : password.activeFocus ? screen.accent : "#52617f"}}
            onAccepted:screen.host.login()
            Component.onCompleted:forceActiveFocus()
        }
        Words {
            anchors.horizontalCenter:parent.horizontalCenter; height:20
            text:screen.host.message || (typeof keyboard!=="undefined" && keyboard.capsLock ? "Caps Lock is on" : "")
            color:screen.wrong ? "#ff7a93" : screen.muted
        }
    }

    // The desktops, and power.
    MouseArea {anchors.fill:parent; visible:screen.choosing; onClicked:screen.choosing=false}
    Rectangle {
        anchors {left:parent.left; right:parent.right; bottom:parent.bottom}
        height:44; color:"#d9070b16"
        Press {
            id:place
            anchors {left:parent.left; leftMargin:20; verticalCenter:parent.verticalCenter}
            enabled:screen.places.count>1 && !screen.host.waiting
            width:Math.min(implicitWidth,screen.width*.4)
            text:screen.places.currentText+(screen.places.count>1 ? "  ▴" : "")
            onClicked:screen.choosing=!screen.choosing
        }
        Row {
            anchors {right:parent.right; rightMargin:20; verticalCenter:parent.verticalCenter}
            spacing:28
            Press {visible:sddm.canSuspend && screen.width>700; text:"Suspend"; onClicked:sddm.suspend()}
            Press {visible:sddm.canReboot; text:"Restart"; onClicked:sddm.reboot()}
            Press {visible:sddm.canPowerOff; text:"Shut down"; onClicked:sddm.powerOff()}
        }
    }
    Rectangle {
        visible:screen.choosing
        anchors {left:parent.left; leftMargin:12; bottom:parent.bottom; bottomMargin:52}
        width:270; height:Math.min(screen.height-100,list.contentHeight+12)
        color:"#f5070b16"; border {width:2; color:screen.accent}
        ListView {
            id:list
            anchors {fill:parent; margins:6}
            clip:true; model:screen.places.count; boundsBehavior:Flickable.StopAtBounds
            delegate:Rectangle {
                required property int index
                readonly property bool here:index===screen.places.currentIndex
                width:list.width; height:34; color:over.containsMouse ? "#2a6ea8ff" : "transparent"
                Words {
                    anchors {fill:parent; leftMargin:12; rightMargin:8} verticalAlignment:Text.AlignVCenter
                    text:screen.places.textAt(parent.index); color:parent.here ? screen.accent : screen.fg
                }
                MouseArea {id:over; anchors.fill:parent; hoverEnabled:true; onClicked:{screen.choosing=false; password.forceActiveFocus(); screen.places.currentIndex=parent.index}}
            }
        }
    }
}
