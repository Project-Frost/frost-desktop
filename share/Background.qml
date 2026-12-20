import QtQuick
import QtQuick.Window
import org.kde.layershell as Shell

// Stay behind Plasma. Its normal desktop takes over once the activity loads.
Window {
    visible: true
    color: "#05192e"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    Shell.Window.anchors: Shell.Window.AnchorTop | Shell.Window.AnchorBottom | Shell.Window.AnchorLeft | Shell.Window.AnchorRight
    Shell.Window.layer: Shell.Window.LayerBackground
    Shell.Window.scope: "frost-background"
    Shell.Window.exclusionZone: -1
    Shell.Window.keyboardInteractivity: Shell.Window.KeyboardInteractivityNone
    width: Math.max(1, Math.min(16384, Screen.width))
    height: Math.max(1, Math.min(16384, Screen.height))
    Image {
        anchors.fill: parent
        sourceSize.width: Math.min(1600, Screen.width * Screen.devicePixelRatio)
        source: "Aurora.png"
        cache: false
        fillMode: Image.PreserveAspectCrop
    }
}
