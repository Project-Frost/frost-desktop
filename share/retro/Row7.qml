// A line in a menu that lights up in light blue under the pointer.
import QtQuick
import Quickshell.Widgets

Item {
    id: row
    property string text
    property string source
    property int iconSize: 32
    property bool light: false          // on glass instead of on white
    property bool chosen: false
    property bool strong: false
    signal clicked()
    implicitHeight: iconSize + 10
    Rectangle {
        anchors.fill: parent
        radius: 3
        visible: touch.containsMouse || row.chosen
        border { width: 1; color: row.light ? "#90ffffff" : "#84acdd" }
        gradient: Gradient {
            GradientStop { position: 0; color: row.light ? "#55ffffff" : "#eef6ff" }
            GradientStop { position: .5; color: row.light ? "#22ffffff" : "#d9eafc" }
            GradientStop { position: 1; color: row.light ? "#44ffffff" : "#c1dcfa" }
        }
    }
    IconImage {
        id: art
        visible: !!row.source
        x: 6; anchors.verticalCenter: parent.verticalCenter
        implicitSize: row.iconSize; source: row.source; asynchronous: true
    }
    Label {
        anchors { fill: parent; leftMargin: row.source ? row.iconSize + 14 : 12; rightMargin: 8 }
        text: row.text; font.bold: row.strong
        color: row.light ? "white" : "#1b2733"
        style: row.light ? Text.Raised : Text.Normal; styleColor: "#80102038"
    }
    MouseArea { id: touch; anchors.fill: parent; hoverEnabled: true; onClicked: row.clicked() }
}
