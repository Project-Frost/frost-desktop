import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id:root
    width:1280; height:800
    color:"#271e39"
    readonly property bool compact:height<650
    property string message:""
    property bool waiting:false
    readonly property string look:({"Frost Retro":"Retro.qml","Frost Zero":"Zero.qml"})[sessions.currentText] || ""
    readonly property Item entry:look && other.item ? other.item.entry : password
    property alias typedName:typed.text
    onEntryChanged:Qt.callLater(()=>entry.forceActiveFocus())
    property date now:new Date()
    Timer {interval:10000; repeat:true; running:true; onTriggered:root.now=new Date()}

    // Read names through SDDM's exported roles. SDDM remembers the last session,
    // and the installer writes the first one.
    Controls.ComboBox {
        id:users; visible:false; model:userModel; textRole:"name"
        currentIndex:userModel.lastIndex>=0 ? userModel.lastIndex : 0
        onCurrentIndexChanged:if(root.entry) {root.entry.clear();root.message=""}
    }
    Controls.ComboBox {
        id:sessions; visible:false; model:sessionModel; textRole:"name"
        currentIndex:sessionModel.lastIndex>=0 ? sessionModel.lastIndex : 0
    }
    function login() {
        const name = users.currentText || typed.text.trim()
        if (!name || waiting) return
        chooser.visible=false
        waiting=true
        message="Signing in…"
        sddm.login(name,entry.text,sessions.currentIndex)
    }
    Connections {
        target:sddm
        function onLoginFailed() {
            root.waiting=false
            root.message="Sign-in failed. Check your password."
            root.entry.clear()
            root.entry.forceActiveFocus()
        }
        function onLoginSucceeded(){root.message="Welcome"}
    }

    component Action:Rectangle {
        id:control
        required property string label
        property bool primary:false
        signal clicked()
        color:primary ? (hover.containsMouse?"#543384":"#6843b8") : (hover.containsMouse?"#5d4974":"#e4271e39")
        width:115; height:42; radius:height/2
        opacity:enabled ? 1 : .55
        Text {
            anchors.centerIn:parent; text:control.label; color:"white"
            font {family:"Noto Sans"; pixelSize:control.primary?16:14; weight:Font.DemiBold}
        }
        MouseArea {
            id:hover; anchors.fill:parent; hoverEnabled:true
            cursorShape:Qt.PointingHandCursor
            onClicked:control.clicked()
        }
    }
    // Each desktop family has its own sign-in screen. Choosing a desktop switches it.
    Loader {id:other; anchors.fill:parent; }
    onLookChanged:showLook()
    Component.onCompleted:showLook()
    function showLook() {if(look) other.setSource(look,{host:root,people:users,places:sessions}); else other.source=""}
    Item {
        id:frost
        anchors.fill:parent; visible:!root.look
        Image {
            anchors.fill:parent
            source:"Alpenglow.png"
            fillMode:Image.PreserveAspectCrop
            asynchronous:true
        }
        Rectangle {anchors.fill:parent; color:"#39231335"}
        Row {
            anchors {top:parent.top; left:parent.left; margins:34}
            visible:!root.compact; spacing:12
            Rectangle {
                width:46; height:46; radius:23; color:"#faf8ff"
                Image {anchors.centerIn:parent; width:36; height:36; source:"logo.png"; sourceSize.width:82; fillMode:Image.PreserveAspectFit}
            }
            Text {anchors.verticalCenter:parent.verticalCenter; text:"Frost Linux"; color:"white"; font.pixelSize:24; font.bold:true}
        }
        Column {
            visible:!root.compact && root.width>850
            anchors {top:parent.top; right:parent.right; margins:36}
            Text {anchors.right:parent.right; text:Qt.formatTime(root.now,"hh:mm"); color:"white"; font.pixelSize:47; font.weight:Font.Medium}
            Text {anchors.right:parent.right; text:Qt.formatDate(root.now,"dddd, d MMMM"); color:"white"; font.pixelSize:16}
        }
        Rectangle {
            id:card
            anchors.centerIn:parent
            anchors.verticalCenterOffset:root.compact ? -29 : 0
            width:Math.min(390,root.width-32); height:root.compact?323:382
            radius:40; color:"#f7faf6ff"; border.color:"#80ffffff"
            Column {
                anchors.centerIn:parent; width:parent.width-64
                spacing:root.compact ? 11 : 16
                Rectangle {
                    anchors.horizontalCenter:parent.horizontalCenter
                    width:root.compact?61:84; height:width; radius:width/2
                    color:"#e4d7ff"
                    Text {
                        anchors.centerIn:parent; text:(users.currentText || typed.text || "F").charAt(0).toUpperCase()
                        color:"#412d68"; font.bold:true; font.pixelSize:parent.width*.49
                    }
                }
                Item {
                    width:parent.width; height:40
                    Action {
                        visible:users.count>1; width:40; height:40; label:"‹"; enabled:!root.waiting
                        onClicked:users.currentIndex=(users.currentIndex-1+users.count)%users.count
                    }
                    Text {
                        visible:!!users.currentText; text:users.currentText; textFormat:Text.PlainText
                        anchors.centerIn:parent; width:parent.width-84; elide:Text.ElideRight
                        font.pixelSize:22; font.weight:Font.DemiBold
                        color:"#271e39"; horizontalAlignment:Text.AlignHCenter
                    }
                    Controls.TextField {
                        id:typed; visible:!users.currentText; width:parent.width; height:40
                        color:"#271e39"; enabled:!root.waiting
                        placeholderText:"Username"; placeholderTextColor:"#786d87"
                        background:Rectangle {radius:19; color:"#eee8f8"}
                        leftPadding:17; onAccepted:password.forceActiveFocus()
                    }
                    Action {
                        anchors.right:parent.right; visible:users.count>1; width:40; height:40; label:"›"; enabled:!root.waiting
                        onClicked:users.currentIndex=(users.currentIndex+1)%users.count
                    }
                }
                Controls.TextField {
                    id:password
                    width:parent.width; height:52; leftPadding:20; rightPadding:16
                    font.pixelSize:16; placeholderText:"Password"; placeholderTextColor:"#786d87"
                    color:"#271e39"; echoMode:TextInput.Password; enabled:!root.waiting
                    focus:true; clip:true; selectionColor:"#6843b8"; selectedTextColor:"white"
                    background:Rectangle {
                        radius:26; color:"#eee8f8"; border.width:2
                        border.color:password.activeFocus ? "#6843b8" : "transparent"
                    }
                    onAccepted:root.login()
                    Component.onCompleted:if(!root.look) forceActiveFocus()
                }
                Action {width:parent.width; height:51; label:"Sign in"; primary:true; enabled:!root.waiting; onClicked:root.login()}
                Text {
                    width:parent.width; height:19; text:root.message
                    color:root.waiting?"#6843b8":"#9d2538"; horizontalAlignment:Text.AlignHCenter
                    font.pixelSize:13
                }
            }
        }
        Row {
            anchors {bottom:parent.bottom; horizontalCenter:parent.horizontalCenter; bottomMargin:root.compact?15:36}
            spacing:10
            Action {
                label:sessions.currentText || "Desktop"; visible:sessions.count>1; enabled:!root.waiting
                width:Math.min(230,sessionText.width+36)
                onClicked:chooser.visible=!chooser.visible
                Text {id:sessionText; visible:false; text:parent.label; font {family:"Noto Sans"; pixelSize:14; weight:Font.DemiBold}}
            }
            Action {label:"Suspend"; visible:sddm.canSuspend; onClicked:sddm.suspend()}
            Action {label:"Restart"; visible:sddm.canReboot; onClicked:sddm.reboot()}
            Action {label:"Power off"; visible:sddm.canPowerOff; onClicked:sddm.powerOff()}
        }
        // The list of installed desktops.
        MouseArea {anchors.fill:parent; visible:chooser.visible; onClicked:chooser.visible=false}
        Rectangle {
            id:chooser
            visible:false; anchors {horizontalCenter:parent.horizontalCenter; bottom:parent.bottom; bottomMargin:root.compact?66:90}
            width:320; height:Math.min(root.height-150,list.contentHeight+24)
            radius:26; color:"#f7faf6ff"; border.color:"#80ffffff"
            ListView {
                id:list
                anchors {fill:parent; margins:12}
                clip:true; model:sessions.count; boundsBehavior:Flickable.StopAtBounds
                delegate:Rectangle {
                    required property int index
                    width:list.width; height:42; radius:21
                    color:index===sessions.currentIndex ? "#6843b8" : row.containsMouse ? "#e4d7ff" : "transparent"
                    Text {
                        anchors {fill:parent; leftMargin:18; rightMargin:18}
                        verticalAlignment:Text.AlignVCenter; elide:Text.ElideRight
                        text:sessions.textAt(parent.index); textFormat:Text.PlainText
                        color:parent.index===sessions.currentIndex ? "white" : "#271e39"
                        font {family:"Noto Sans"; pixelSize:15}
                    }
                    MouseArea {
                        id:row; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        onClicked:{sessions.currentIndex=parent.index; chooser.visible=false; root.entry.forceActiveFocus()}
                    }
                }
            }
        }
    }
}
