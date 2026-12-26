// The background. A new one fades in over the old one.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: wall
    required property var shell
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: shell.theme.bg
    WlrLayershell.namespace: "frost-zero-wallpaper"
    WlrLayershell.layer: WlrLayer.Background
    readonly property string picture: shell.state.background ? "file://" + encodeURI(shell.state.background) : ""
    property bool second: false
    onPictureChanged: {
        const next = second ? one : two
        if (next.source == picture) next.shown()
        else next.source = picture
    }
    component Sheet: Image {
        id: sheet
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false
        sourceSize: Qt.size(wall.width * wall.screen.devicePixelRatio, wall.height * wall.screen.devicePixelRatio)
        opacity: 0
        Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.InOutQuad } }
        function shown() { wall.second = sheet === two; one.opacity = wall.second ? 0 : 1; two.opacity = wall.second ? 1 : 0 }
        onStatusChanged: if (status === Image.Ready && source == wall.picture) shown()
    }
    Sheet { id: one }
    Sheet { id: two }
    Component.onCompleted: if (picture) one.source = picture
}
