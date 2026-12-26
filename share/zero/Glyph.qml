import QtQuick

Text {
    required property var shell
    color: shell.theme.fg
    font { family: shell.glyphs; pixelSize: 13 }
    textFormat: Text.PlainText
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
