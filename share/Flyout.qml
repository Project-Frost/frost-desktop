import QtQuick
import QtQuick.Window
import org.kde.layershell as Shell

// Claim only the work area, so both panels remain usable while a menu is open.
// The dismiss surface exists only for the lifetime of the menu.
Window {
    id: popup
    required property var bar
    visible:true
    flags:Qt.FramelessWindowHint
    color:"transparent"
    width:Screen.width
    height:Math.max(1,Screen.height-bar.height-58)
    Shell.Window.anchors:Shell.Window.AnchorTop
    Shell.Window.layer:Shell.Window.LayerTop
    Shell.Window.scope:"frost-popup"
    Shell.Window.exclusionZone:0
    Shell.Window.keyboardInteractivity:Shell.Window.KeyboardInteractivityExclusive
    Component.onCompleted:requestActivate()
    MouseArea {
        id:dismiss
        anchors.fill:parent
        acceptedButtons:Qt.AllButtons
        onClicked:mouse=>{
            if(!content.contains(content.mapFromItem(dismiss,mouse.x,mouse.y))) popup.bar.menu=""
        }
    }
    Loader {
        id:content
        focus:true
        x:popup.bar.menu==="apps" ? (parent.width-width)/2 : popup.bar.menu==="overview" ? 12 : parent.width-width-12
        y:popup.bar.menu==="apps" ? parent.height-height : 2
        sourceComponent:popup.bar.menu==="apps" ? apps : popup.bar.menu==="overview" ? overview : settings
        Component {id:apps; Start {bar:popup.bar}}
        Component {id:overview; Overview {bar:popup.bar}}
        Component {id:settings; Hub {bar:popup.bar}}
    }
}
