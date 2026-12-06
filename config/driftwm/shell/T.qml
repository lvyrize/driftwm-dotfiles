import QtQuick

Text {
    property bool dim: false
    property bool small: false
    property bool bold: false
    color: Theme.cream
    opacity: dim ? 0.58 : 1
    font.family: Theme.font
    font.pixelSize: small ? 11 : 13
    font.weight: bold ? Font.Bold : Font.Medium
    textFormat: Text.PlainText
    renderType: Text.QtRendering
    elide: Text.ElideRight
    maximumLineCount: 1
}
