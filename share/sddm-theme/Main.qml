// Frost SDDM greeter — one centred card over the Aurora wallpaper.
// Mirrors the desktop shell: translucent dark pill, rounded corners,
// pale-blue accent on focus, LunariaOS-style typography.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#050a14"

    property int selectedUser: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property string userName: userModel.data(userModel.index(selectedUser, 0), Qt.UserRole + 1) || ""
    property string message: ""

    // Background — the same Aurora art the installed desktop uses.
    Image {
        anchors.fill: parent
        source: "Aurora.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle { anchors.fill: parent; color: "#601020302a" }

    // Clock, top-right.
    Column {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 44
        spacing: 2
        property string clock: Qt.formatDateTime(new Date(), "hh:mm")
        property string date:  Qt.formatDateTime(new Date(), "dddd, d MMMM")
        Timer {
            interval: 10000; repeat: true; running: true
            onTriggered: { parent.clock = Qt.formatDateTime(new Date(), "hh:mm")
                           parent.date  = Qt.formatDateTime(new Date(), "dddd, d MMMM") }
        }
        Text { text: parent.clock; color: "#eaf4ff"; font.pixelSize: 54; font.weight: Font.Thin; horizontalAlignment: Text.AlignRight; anchors.right: parent.right }
        Text { text: parent.date;  color: "#a8c2e8"; font.pixelSize: 16; horizontalAlignment: Text.AlignRight; anchors.right: parent.right }
    }

    // Logo + wordmark, top-left.
    Row {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 44
        spacing: 14
        Image { source: "logo.png"; width: 44; height: 44; fillMode: Image.PreserveAspectFit }
        Column {
            Text { text: "Frost Linux"; color: "#eaf4ff"; font.pixelSize: 22; font.bold: true }
            Text { text: "Sign in to continue"; color: "#88a5c4"; font.pixelSize: 13 }
        }
    }

    // Centred card.
    Rectangle {
        id: card
        width: 440
        height: 420
        anchors.centerIn: parent
        radius: 28
        color: "#e62a3344"
        border.color: "#30ffffff"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 38
            spacing: 18

            // Avatar.
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 96; height: 96
                radius: 48
                color: "#1b2638"
                border.color: "#30ffffff"
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: root.userName.length ? root.userName.charAt(0).toUpperCase() : "?"
                    color: "#bfe2ff"; font.pixelSize: 44; font.bold: true
                }
            }

            // User picker (tap to cycle), falls back to typed login.
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 6
                Rectangle {
                    Layout.preferredWidth: 32; Layout.preferredHeight: 32
                    radius: 16; color: prevHover.containsMouse ? "#20ffffff" : "transparent"
                    Text { anchors.centerIn: parent; text: "\u2039"; color: "#cfe0f6"; font.pixelSize: 22 }
                    MouseArea { id: prevHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: if (userModel.count > 0) root.selectedUser = (root.selectedUser - 1 + userModel.count) % userModel.count }
                }
                Text {
                    text: root.userName || "unknown"
                    color: "#eaf4ff"; font.pixelSize: 20; font.bold: true
                    Layout.preferredWidth: 220
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                }
                Rectangle {
                    Layout.preferredWidth: 32; Layout.preferredHeight: 32
                    radius: 16; color: nextHover.containsMouse ? "#20ffffff" : "transparent"
                    Text { anchors.centerIn: parent; text: "\u203A"; color: "#cfe0f6"; font.pixelSize: 22 }
                    MouseArea { id: nextHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: if (userModel.count > 0) root.selectedUser = (root.selectedUser + 1) % userModel.count }
                }
            }

            // Password field.
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                radius: 14
                color: "#1b2638"
                border.color: password.activeFocus ? "#6daedb" : "#30ffffff"
                border.width: 1
                TextField {
                    id: password
                    anchors.fill: parent
                    anchors.leftMargin: 16; anchors.rightMargin: 16
                    background: null
                    placeholderText: "Password"
                    echoMode: TextInput.Password
                    color: "#eaf4ff"
                    font.pixelSize: 15
                    selectByMouse: true
                    focus: true
                    onAccepted: root.doLogin()
                    cursorDelegate: Rectangle { color: "#eaf4ff"; width: 1 }
                    Component.onCompleted: password.forceActiveFocus()
                }
            }

            // Session picker (compact row).
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text { text: "Session"; color: "#88a5c4"; font.pixelSize: 13; Layout.preferredWidth: 70 }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 10; color: "#1b2638"; border.color: "#30ffffff"; border.width: 1
                    ComboBox {
                        anchors.fill: parent
                        anchors.leftMargin: 10; anchors.rightMargin: 10
                        background: null
                        model: sessionModel
                        textRole: "name"
                        currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                        id: session
                        font.pixelSize: 13
                        contentItem: Text {
                            text: session.displayText
                            color: "#eaf4ff"; font.pixelSize: 13
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            // Sign-in button.
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 180
                Layout.preferredHeight: 44
                radius: 22
                color: signin.pressed ? "#0b4a84" : (signin.containsMouse ? "#1268ee" : "#0f5db0")
                Text { anchors.centerIn: parent; text: "Sign in"; color: "#eaf4ff"; font.pixelSize: 15; font.bold: true }
                MouseArea { id: signin; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: root.doLogin() }
            }

            Text {
                Layout.fillWidth: true
                text: root.message
                color: "#ff9db1"; font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
        }
    }

    // Power / restart row, bottom-centre.
    Row {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.margins: 44
        spacing: 12

        Repeater {
            model: [
                { label: "\u23FB  Power off", kind: "power",   enabled: sddm.canPowerOff },
                { label: "\u21BB  Restart",   kind: "restart", enabled: sddm.canReboot   },
                { label: "\u23FE  Suspend",   kind: "suspend", enabled: sddm.canSuspend  }
            ]
            delegate: Rectangle {
                required property var modelData
                width: 148; height: 38
                radius: 19
                color: hover.containsMouse ? "#2a3344" : "#1a2130"
                border.color: "#30ffffff"; border.width: 1
                opacity: modelData.enabled ? 1.0 : 0.4
                Text { anchors.centerIn: parent; text: modelData.label; color: "#eaf4ff"; font.pixelSize: 13 }
                MouseArea {
                    id: hover; anchors.fill: parent; hoverEnabled: true
                    cursorShape: modelData.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (!modelData.enabled) return
                        if (modelData.kind === "power")   sddm.powerOff()
                        if (modelData.kind === "restart") sddm.reboot()
                        if (modelData.kind === "suspend") sddm.suspend()
                    }
                }
            }
        }
    }

    function doLogin() {
        if (!root.userName.length) { root.message = "Pick a user first"; return }
        sddm.login(root.userName, password.text, session.currentIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() { root.message = "Wrong password"; password.text = ""; password.forceActiveFocus() }
        function onLoginSucceeded() { root.message = "" }
    }
}
