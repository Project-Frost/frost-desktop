import QtQuick

Text {
    required property var shell
    color: shell.theme.fg
    font { family: shell.font; pixelSize: 12 }
    textFormat: Text.PlainText
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
