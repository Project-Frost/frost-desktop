import QtQuick
import QtQuick.Shapes
import "Symbols.js" as Symbols

Item {
    id: glyph
    required property string name
    property color ink: "white"
    property real weight: 1.9
    implicitWidth: 22
    implicitHeight: implicitWidth
    Shape {
        width: 24; height: 24
        anchors.centerIn: parent
        scale: Math.min(glyph.width,glyph.height)/24
        antialiasing: true
        ShapePath {
            strokeColor: glyph.ink
            strokeWidth: glyph.weight
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: Symbols.paths[glyph.name] || "" }
        }
    }
}
