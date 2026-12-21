import QtQuick
import QtCore

// Preferences are local to the signed-in user and shared by every shell surface.
QtObject {
    id: theme
    property Settings preferences: Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/frost/appearance.ini"
        property string wallpaper: "Alpenglow"
        property string clock: "Flower"
        property bool night: false
    }
    readonly property var scenes: [
        {name:"Alpenglow", file:"Alpenglow.png", accent:"#d8c6ff", primary:"#684496", deep:"#271e39",
         surface:"#faf5ff", muted:"#ebe3f6", warm:"#ffd9bd", cool:"#b9efdf"},
        {name:"Glacier", file:"Aurora.png", accent:"#b7daff", primary:"#265e98", deep:"#12253e",
         surface:"#f1f7ff", muted:"#dbe9fb", warm:"#c7caff", cool:"#9ce8ec"},
        {name:"Dawn", file:"Dawn.svg", accent:"#ffc3d5", primary:"#89415d", deep:"#321f32",
         surface:"#fff5f7", muted:"#f5e3eb", warm:"#ffe1a8", cool:"#dbceff"}
    ]
    readonly property var scene: scenes.find(s => s.name === preferences.wallpaper) || scenes[0]
    readonly property bool night: preferences.night
    readonly property color ink: night ? scene.surface : scene.deep
    readonly property color sub: Qt.alpha(ink,.72)
    readonly property color surface: night ? scene.deep : scene.surface
    readonly property color container: night ? Qt.lighter(surface,1.42) : scene.muted
    readonly property color primary: night ? scene.accent : scene.primary
    readonly property color contrast: night ? scene.deep : "white"
    readonly property color accent: scene.accent
    readonly property color deep: scene.deep
    readonly property color warm: scene.warm
    readonly property color cool: scene.cool
    readonly property color glass: Qt.alpha(Qt.darker(deep,1.22),.93)
    readonly property color edge: Qt.alpha(scene.surface,.20)
    readonly property string font: "Noto Sans"
    property date now: new Date()
    // A single timer drives the clock face, calendar and status bar.
    property Timer minute: Timer {
        interval: Math.max(100, 60000 - theme.now.getSeconds()*1000 - theme.now.getMilliseconds())
        running: true
        onTriggered: { theme.now = new Date(); restart() }
    }
}
