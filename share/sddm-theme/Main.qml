import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id:root
    width:1280; height:800
    color:"#271e39"
    readonly property bool compact:height<650
    property string message:""
    property bool waiting:false
    property date now:new Date()
    Timer {interval:10000; repeat:true; running:true; onTriggered:root.now=new Date()}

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
    // Read names through SDDM's exported roles. Always start the Frost session
    // selector so a command-line environment choice survives the next login.
    Controls.ComboBox {
        id:users; visible:false; model:userModel; textRole:"name"
        currentIndex:userModel.lastIndex>=0 ? userModel.lastIndex : 0
        onCurrentIndexChanged:if(password) {password.clear();root.message=""}
    }
    Controls.ComboBox {
        id:sessions; visible:false; model:sessionModel; textRole:"name"
        currentIndex:sessionModel.lastIndex>=0 ? sessionModel.lastIndex : 0
    }
    function login() {
        const name = users.currentText || typed.text.trim()
        if (!name || waiting) return
        const session=sessions.find("Frost Desktop")
        waiting=true
        message="Signing in…"
        sddm.login(name,password.text,session>=0 ? session : sessions.currentIndex)
    }
    Connections {
        target:sddm
        function onLoginFailed() {
            root.waiting=false
            root.message="Sign-in failed. Check your password."
            password.clear()
            password.forceActiveFocus()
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
                Component.onCompleted:forceActiveFocus()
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
        Action {label:"Suspend"; visible:sddm.canSuspend; onClicked:sddm.suspend()}
        Action {label:"Restart"; visible:sddm.canReboot; onClicked:sddm.reboot()}
        Action {label:"Power off"; visible:sddm.canPowerOff; onClicked:sddm.powerOff()}
    }
}
