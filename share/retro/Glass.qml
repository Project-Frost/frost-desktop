// A sheet of glass. The blur behind it comes from the window it is in.
import QtQuick

Rectangle {
    id: glass
    property color tint: "#6f9fd0"
    property real strength: .42
    radius: 7
    color: Qt.rgba(tint.r, tint.g, tint.b, strength)
    border { width: 1; color: "#c0142a44" }
    Rectangle {
        anchors { fill: parent; margins: 1 }
        radius: Math.max(0, glass.radius - 1)
        color: "transparent"
        border { width: 1; color: "#90ffffff" }
        gradient: Gradient {
            GradientStop { position: 0; color: "#66ffffff" }
            GradientStop { position: .16; color: "#22ffffff" }
            GradientStop { position: .5; color: "#08ffffff" }
            GradientStop { position: 1; color: "#26ffffff" }
        }
    }
}
