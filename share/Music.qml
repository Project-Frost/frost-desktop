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
    background: Rectangle {
        gradient: Gradient { GradientStop { position: 0; color: "#203f77" } GradientStop { position: 1; color: "#09132b" } }
    }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 34; spacing: 16
        Image { source: "Aurora.png"; sourceSize.width: 400; Layout.preferredHeight: 160; Layout.fillWidth: true; fillMode: Image.PreserveAspectFit }
        Label { Layout.fillWidth: true; color: "white"; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 21; font.bold: true
            elide: Text.ElideMiddle
            text: player.error ? player.errorString : (win.playlist.length ? decodeURIComponent(player.source.toString().split("/").pop()) : "Your music") }
        Slider {
            Layout.fillWidth: true; from: 0; to: Math.max(1, player.duration)
            value: player.position; onMoved: player.position = value
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Button { text: "Previous"; onClicked: win.select(-1) }
            Button { text: player.playing ? "Pause" : "Play"; onClicked: !win.playlist.length ? picker.open() : player.playing ? player.pause() : player.play() }
            Button { text: "Next"; onClicked: win.select(1) }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Button { text: "Open music…"; onClicked: picker.open() }
            Label { text: "Volume"; color: "#c5e1ff" }
            Slider { id: volume; value: .65; Layout.preferredWidth: 125 }
        }
    }
}
