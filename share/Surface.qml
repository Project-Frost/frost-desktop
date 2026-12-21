import QtQuick

// A small contact shadow. No blur pass or additional full-size texture.
Item {
    id: surface
    property color fill: "transparent"
    property color edge: "transparent"
    property real radius: Math.min(width,height)/2
    Rectangle {
        anchors.fill: parent; anchors.topMargin: 3; anchors.bottomMargin: -5
        anchors.leftMargin: -1; anchors.rightMargin: -1
        radius: surface.radius+1; color: "#140e0622"
    }
    Rectangle {
        anchors.fill: parent; anchors.topMargin: 1; anchors.bottomMargin: -2
        radius: surface.radius; color: "#240e0622"
    }
    Rectangle {
        anchors.fill: parent
        radius: surface.radius; color: surface.fill; border.color: surface.edge
        Behavior on color { ColorAnimation { duration: 170 } }
    }
}
