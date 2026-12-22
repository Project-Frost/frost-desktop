import QtQuick
import QtQuick.Window
import QtQuick.Controls

Window {
    id: tour
    title: "Serpantinum on Frost"
    flags: Qt.Window | Qt.FramelessWindowHint
    visible: true
    color: "#171827"
    width: Math.min(640, Screen.width - 32)
    height: Math.min(474, Screen.height - 70)
    property int page: 0
    readonly property var slides: [
        { heading: "Meet Serpantinum", text: "Your Frost desktop runs on Hyprland. Press Super (the Windows key) with a letter to get started.",
          keys: [["Super + R", "Apps"], ["Super + Q", "Kitty"], ["Super + E", "Files"]] },
        { heading: "Make room for focus", text: "Give each project its own workspace. Keep a window close by sending it to the scratchpad, then toggle it from anywhere.",
          keys: [["Super + 1–9", "Workspace"], ["Super + Shift + S", "Send to scratchpad"], ["Super + S", "Show or hide"]] },
        { heading: "Make it yours", text: "Open the system panel with Super + A. For themes, wallpaper and dock preferences, run this command in Kitty.",
          keys: [["serpantinum settings", "Appearance and layout"]] }
    ]
    function advance() {
        if (page === slides.length - 1) close()
        else page++
    }
    Shortcut { sequence: "Escape"; onActivated: tour.close() }
    Shortcut { sequence: "Right"; onActivated: tour.advance() }
    Shortcut { sequence: "Left"; onActivated: tour.page = Math.max(0, tour.page - 1) }
    Shortcut { sequence: "Return"; onActivated: tour.advance() }

    component ActionButton: Button {
        id: button
        property bool primary: false
        implicitHeight: 40
        implicitWidth: label.implicitWidth + 34
        contentItem: Text {
            id: label
            text: button.text
            color: button.primary ? "#211934" : "#f6f3ff"
            font { family: "Noto Sans"; pixelSize: 14; weight: Font.DemiBold }
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: height / 2
            color: button.primary ? (button.hovered ? "#eadfff" : "#d4bbff")
                                  : (button.hovered ? "#484860" : "#29293e")
            border.color: button.visualFocus ? "#ffffff" : "transparent"
            border.width: 2
        }
    }
    Rectangle { anchors.fill: parent; color: tour.color }
    Image {
        id: hero
        width: parent.width
        height: Math.max(64, tour.height - 310)
        source: "Alpenglow.png"
        sourceSize.width: 1280
        fillMode: Image.PreserveAspectCrop
        clip: true
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: "#50171827" }
                GradientStop { position: 0.6; color: "#10171827" }
                GradientStop { position: 1; color: "#171827" }
            }
        }
        Rectangle {
            x: 22; y: 16; width: 130; height: 36; radius: 18; color: "#eef8f7ff"
            Image { x: 10; y: 4; width: 28; height: 28; source: "logo.png"; fillMode: Image.PreserveAspectFit }
            Text { x: 43; anchors.verticalCenter: parent.verticalCenter; text: "Frost Linux"; color: "#22213a"; font.pixelSize: 14; font.bold: true }
        }
        ActionButton {
            anchors { right: parent.right; top: parent.top; margins: 16 }
            text: "Skip  ·  Esc"
            onClicked: tour.close()
        }
    }
    Column {
        x: 32; y: hero.height; width: parent.width - 64; spacing: 10
        Text {
            text: tour.slides[tour.page].heading
            color: "#faf7ff"
            font { family: "Noto Sans"; pixelSize: 30; weight: Font.Bold }
        }
        Text {
            width: parent.width
            text: tour.slides[tour.page].text
            color: "#c5c6dc"; wrapMode: Text.WordWrap
            font { family: "Noto Sans"; pixelSize: 15 }
            lineHeight: 1.15
        }
        Row {
            width: parent.width; spacing: 8
            Repeater {
                model: tour.slides[tour.page].keys
                Rectangle {
                    required property var modelData
                    width: (parent.width + 8) / tour.slides[tour.page].keys.length - 8
                    height: 68; radius: 15; color: "#24263a"
                    Column {
                        anchors.centerIn: parent; spacing: 4
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData[0]; font.pixelSize: tour.width < 540 ? 12 : 15; font.bold: true; color: "#dbcbff" }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData[1]; font.pixelSize: 12; color: "#c0c5d9" }
                    }
                }
            }
        }
    }
    Row {
        anchors { left: parent.left; bottom: parent.bottom; margins: 34 }
        spacing: 6
        Repeater {
            model: tour.slides.length
            Rectangle {
                required property int index
                width: index === tour.page ? 24 : 7; height: 7; radius: 4
                color: index === tour.page ? "#d4bbff" : "#535369"
                Behavior on width { NumberAnimation { duration: 160 } }
            }
        }
    }
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 20 }
        spacing: 10
        ActionButton { visible: tour.page > 0; text: "Back"; onClicked: tour.page-- }
        ActionButton { primary: true; text: tour.page === 2 ? "Start using Frost" : "Next  →"; onClicked: tour.advance() }
    }
}
