import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import QtMultimedia

ApplicationWindow {
    id: win
    title: "Frost Music"
    width: 580; height: 480; minimumWidth: 430; minimumHeight: 420
    visible: true
    property int index: 0
    property var playlist: []
    function select(delta) {
        if (!playlist.length) { picker.open(); return }
        index = (index + delta + playlist.length) % playlist.length
        player.source = playlist[index]
        player.play()
    }
    FileDialog {
        id: picker
        fileMode: FileDialog.OpenFiles
        nameFilters: ["Music (*.mp3 *.m4a *.ogg *.flac *.wav *.opus)", "All files (*)"]
        onAccepted: { win.playlist = selectedFiles; win.index = 0; win.select(0) }
    }
    MediaPlayer {
        id: player
        audioOutput: AudioOutput { volume: volume.value }
        onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia && win.playlist.length > 1) win.select(1)
    }
    Theme {id:skin}
    background:Rectangle {color:skin.surface}
    function stamp(ms) {
        const seconds=Math.max(0,Math.floor(ms/1000))
        return Math.floor(seconds/60)+":"+String(seconds%60).padStart(2,"0")
    }
    component Bar:Slider {
        id:bar
        implicitHeight:28
        background:Rectangle {
            x:bar.leftPadding; y:(bar.height-height)/2
            width:bar.availableWidth; height:8; radius:4; color:skin.container
            Rectangle {width:bar.visualPosition*parent.width; height:8; radius:4; color:skin.primary}
        }
        handle:Rectangle {
            x:bar.leftPadding+bar.visualPosition*(bar.availableWidth-width); y:(bar.height-height)/2
            width:16; height:16; radius:8; color:skin.primary
        }
    }
    component Key:Button {
        id:key
        property string symbol:""
        property color tint:skin.container
        Layout.preferredHeight:52; Layout.preferredWidth:76
        background:Rectangle {
            radius:key.hovered?18:26; color:key.pressed?Qt.darker(key.tint,1.1):key.tint
        }
        contentItem:Item {
            Glyph {visible:!!key.symbol; anchors.centerIn:parent; name:key.symbol; ink:skin.ink}
            Text {visible:!key.symbol; anchors.centerIn:parent; color:skin.ink; text:key.text; font.weight:Font.DemiBold}
        }
    }
    ColumnLayout {
        anchors.fill:parent; anchors.margins:28; spacing:13
        Item {
            Layout.fillWidth:true; Layout.fillHeight:true; Layout.minimumHeight:90
            Rectangle {
                height:Math.min(190,parent.height); width:height; radius:width/2
                anchors.centerIn:parent; color:skin.deep; border.width:5; border.color:skin.accent
                Repeater {
                    model:4
                    Rectangle {
                        required property int index
                        anchors.centerIn:parent; width:parent.width*(.91-.094*index); height:width; radius:width/2
                        border.color:"#38ffffff"; color:"transparent"
                    }
                }
                Image {
                    source:"icons/music.svg"; anchors.centerIn:parent; width:parent.width*.53; height:width; sourceSize.width:175
                }
            }
        }
        Label {
            Layout.fillWidth:true; color:skin.ink; horizontalAlignment:Text.AlignHCenter; font.pixelSize:21; font.bold:true
            elide:Text.ElideMiddle; textFormat:Text.PlainText
            text:player.error ? player.errorString : win.playlist.length ? decodeURIComponent(player.source.toString().split("/").pop()) : "Your music"
        }
        RowLayout {
            Label {color:skin.sub; text:win.stamp(player.position)}
            Bar {Layout.fillWidth:true;from:0;to:Math.max(1,player.duration); value:player.position; onMoved:player.position=value}
            Label {color:skin.sub; text:win.stamp(player.duration)}
        }
        RowLayout {
            Layout.alignment:Qt.AlignHCenter; spacing:10
            Key {symbol:"previous";Accessible.name:"Previous";onClicked:win.select(-1)}
            Key {
                Layout.preferredWidth:105; symbol:player.playing?"pause":"play"
                Accessible.name:player.playing?"Pause":"Play"
                tint:skin.night ? Qt.lighter(skin.deep,2.1) : skin.accent
                onClicked:!win.playlist.length ? picker.open() : player.playing ? player.pause() : player.play()
            }
            Key {symbol:"next";Accessible.name:"Next";onClicked:win.select(1)}
        }
        RowLayout {
            Layout.alignment:Qt.AlignHCenter; spacing:13
            Key {Layout.preferredWidth:134; Layout.preferredHeight:40; text:"Open music…"; onClicked:picker.open()}
            Glyph {name:volume.value?"sound":"mute"; ink:skin.ink; Layout.preferredWidth:20; Layout.preferredHeight:20}
            Bar {id:volume;value:.65;Layout.preferredWidth:130;Accessible.name:"Volume"}
        }
    }
}
